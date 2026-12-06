@echo off
rem pc.bat - Pascal (ISO 7185 / Turbo Pascal 3) to batch file compiler.
rem usage: pc.bat [-tokens] source.pas [output.bat]
setlocal DisableDelayedExpansion
set "PC_SELF=%~f0"
set "PC_MODE=compile"
if /i "%~1"=="-tokens" (set "PC_MODE=tokens") else goto :args_done
shift
:args_done
if "%~1"=="" goto :usage
set "PC_SRC=%~f1"
set "PC_OUT=%~dpn1.bat"
if not "%~2"=="" set "PC_OUT=%~f2"
if not exist "%PC_SRC%" (
  echo pc: cannot open %1 1>&2
  exit /b 2
)
set "PC_FS=%SystemRoot%\System32\findstr.exe"
set NL=0
for /f "tokens=1* delims=:" %%A in ('%PC_FS% /n /r /c:".*" "%PC_SRC%"') do (
  set "L%%A=%%B"
  set "NL=%%A"
)
call :tables
setlocal EnableDelayedExpansion
set ERR=0
call :mktd
call :lex
if not !ERR!==0 (
  rd /s /q "!PC_TD!" 2>nul
  exit /b 1
)
set "SRCDIR=%~dp1"
call :units
if not !ERR!==0 (
  rd /s /q "!PC_TD!" 2>nul
  exit /b 1
)
if "!PC_MODE!"=="tokens" (
  for /l %%T in (1,1,!nt!) do echo(!TL%%T! !TK%%T! [!TV%%T!]
  rd /s /q "!PC_TD!" 2>nul
  exit /b 0
)
set "KF=!PC_TD!\k.txt"
break> "!KF!"
set "pdn=0"
call :cgscan

call :compile > "!PC_OUT!"
if defined USE_SCMP (
  call :copylib SCMP
  call :copylib ORD
  call :copylib ORDC
) >> "!PC_OUT!"
if defined USE_PAD call :copylib PAD >> "!PC_OUT!"
if defined USE_MATH set "USE_REAL=1"
if defined USE_REAL (
  call :copylib REAL
  set "USE_HALT=1"
) >> "!PC_OUT!"
if defined USE_MATH call :copylib MATH >> "!PC_OUT!"
if defined USE_FILE (
  call :copylib FILE
  set "USE_HALT=1"
) >> "!PC_OUT!"
if defined USE_BFILE (
  call :copylib BFILE
  set "USE_HALT=1"
) >> "!PC_OUT!"
if defined USE_SEOF call :copylib SEOF >> "!PC_OUT!"
if defined USE_CRT call :copylib CRT >> "!PC_OUT!"
if defined USE_RCHK (
  call :copylib RCHK
  set "USE_HALT=1"
) >> "!PC_OUT!"
if defined USE_HALT call :copylib HALT >> "!PC_OUT!"
call :ctlemit >> "!PC_OUT!"
type "!KF!" >> "!PC_OUT!"
del "!KF!" 2>nul
rd /s /q "!PC_TD!" 2>nul
"%PC_FS%" /b /c:"::@C" /c:"::@O" /c:"::@T" "!PC_SELF!" >> "!PC_OUT!"
if defined USE_BFILE "%PC_FS%" /b /c:"::@H" "!PC_SELF!" >> "!PC_OUT!"
exit /b 0

:usage
echo usage: pc.bat [-tokens] source.pas [output.bat]
exit /b 2

rem ---------------------------------------------------------------------------
rem Tables. Runs with delayed expansion disabled, so ! and ^ stay literal.
rem ---------------------------------------------------------------------------
:tables
set "@B=!"
set "@P=%%"
set "@Q=""
set "@A=&"
set "@R=)"
set "@L=<"
set "@G=>"
set "@V=|"
set "@C=^"
set "TAB=	"
for %%W in (constructor destructor and array begin case const div do downto else end file for function goto if in label mod nil not of or packed procedure program record repeat set then to type until var while with xor shl shr uses) do set "KW_%%W=%%W"
for %%C in (a b c d e f g h i j k l m n o p q r s t u v w x y z _) do set "IDC_%%C=1"
for %%C in (0 1 2 3 4 5 6 7 8 9) do (
  set "IDC_%%C=1"
  set "DIG_%%C=1"
  set "HEX_%%C=1"
)
for %%C in (a b c d e f) do set "HEX_%%C=1"
set "OPC_+=1"
set "OPC_-=1"
set "OPC_*=1"
set "OPC_/=1"
set "OPC_<=1"
set "OPC_>=1"
set "OPC_(=1"
set "OPC_)=1"
set "OPC_[=1"
set "OPC_]=1"
set "OPC_,=1"
set "OPC_;=1"
set "OPC_:=1"
set "OPC_.=1"
set "OPC_^=1"
set "OPC_@=1"
for %%W in (const type var procedure function label constructor destructor) do set "DECL_%%W=1"
set "SLK_S=1"
for %%P in ("black=0" "blue=1" "green=2" "cyan=3" "red=4" "magenta=5" "brown=6" "lightgray=7" "darkgray=8" "lightblue=9" "lightgreen=10" "lightcyan=11" "lightred=12" "lightmagenta=13" "yellow=14" "white=15" "blink=128") do for /f "tokens=1,2 delims==" %%A in (%%P) do set "CRTC_%%A=%%B"
set "SLK_C=1"
set "BO_*=mul"
set "BO_/=rdiv"
for %%P in ("+=add" "-=sub" "<>=ne" "and=and" "or=or" "xor=xor" "div=div" "mod=mod" "shl=shl" "shr=shr" "in=in") do for /f "tokens=1,2 delims==" %%A in (%%P) do set "BO_%%A=%%B"
set "BO_<=lt"
set "BO_>=gt"
for %%P in (add sub or xor) do set "PR_%%P=2"
for %%P in (mul rdiv div mod and shl shr) do set "PR_%%P=3"
for %%P in (eq ne lt le gt ge in) do set "PR_%%P=1"
set "ADV=set /a tp+=1&for %%# in (!tp!) do (set tk=!TK%%#!&set tv=!TV%%#!&set tl=!TL%%#!)"
set "TMP=set /a tmpn+=1&set tn=!CP!#!tmpn!"
set "POP=for %%# in (!xsp!) do (set xt=!XT%%#!&set xv=!XV%%#!&set xq=!XQ%%#!&set xn=!XN%%#!)&set /a xsp-=1"
set "PUSH=set /a xsp+=1&for %%# in (!xsp!) do (set XT%%#=!xt!&set XV%%#=!xv!&set XQ%%#=!xq!&set XN%%#=!xn!)"
set "LOOKUP=set fs=&set ls=!sc!&for /l %%# in (1,1,32) do if not defined fs if not !ls!==0 (if defined Y!ls!_!lkn! (for %%$ in (!ls!_!lkn!) do set fs=!Y%%$!) else for %%$ in (!ls!) do set ls=!SCP%%$!)"
set "PFX=if !pl!==0 (set px=G_) else if !pl!==!lev! (set px=F!CFR!_) else set px=F!@P!D!pl!!@P!_"
set "IFOP=set io=&(for %%# in (!xt!) do if !TC%%#!==O (if !xq!==c (set io=!xv!) else if !xq!==s set io=!@B!!xn!!@B!))&if not defined io call :ifop"
set "WITHF=set wf=&if !nws! GTR 0 for /l %%# in (!nws!,-1,1) do if not defined wf for %%$ in (!WST%%#!) do if defined TF%%$_!wfn! set wf=%%#"
for /f "tokens=1* delims=:" %%A in ('%PC_FS% /b /c:"::@" "%PC_SELF%"') do set "%%A=%%B"
exit /b 0

rem ---------------------------------------------------------------------------
rem Lexer: L1..L<NL> -> tokens TK<i> (kind), TV<i> (value), TL<i> (line).
rem Kinds: I identifier, K keyword, N integer, R real, S string, C char code,
rem        O operator, E end of file.
rem States: 0 normal, 1 {comment}, 2 (*comment*), 3 ident, 4 int, 5 string,
rem         6 #charcode, 7 $hex, 8 real fraction, 10 exponent sign, 11 exponent,
rem         99 char consumed (back to 0 at the end of the iteration).
rem ---------------------------------------------------------------------------
:lex
if not defined LEXAPP set "nt=0"
set "st=0"
for /l %%N in (1,1,!NL!) do (
  set "s=!L%%N! "
  set "t=#!s!"
  set len=0
  for %%P in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!t:~%%P,1!"=="" (
    set /a "len+=%%P"
    set "t=!t:~%%P!"
  )
  set /a lm1=len-1, skip=0
  for /l %%I in (0,1,!lm1!) do (
    set "c=!s:~%%I,1!"
    set "c2=!s:~%%I,2!"
    set cz=0
    if !skip! GTR 0 (set /a skip-=1) else (
      if !st!==3 (
        if defined IDC_!c! (set "tok=!tok!!c!" & set cz=1) else (
          set /a nt+=1
          if defined KW_!tok! (
            for %%W in (!tok!) do set "TV!nt!=!KW_%%W!"
            set "TK!nt!=K"
          ) else (
            set "TK!nt!=I"
            set "TV!nt!=!tok!"
          )
          set "TL!nt!=%%N"
          set st=0
        )
      )
      if !cz!==0 if !st!==4 (
        if defined DIG_!c! (set "tok=!tok!!c!" & set cz=1) else (
          set "c3=!c2:~1,1!"
          if "!c!"=="." if defined DIG_!c3! (set "tok=!tok!." & set "st=8" & set cz=1)
          if !cz!==0 if /i "!c!"=="e" (set "tok=!tok!e" & set "st=10" & set cz=1)
          if !cz!==0 (
            for /f "tokens=* delims=0" %%Z in ("!tok!") do set "tok=%%Z"
            if not defined tok set "tok=0"
            set /a nt+=1
            set "TK!nt!=N"
            set "TV!nt!=!tok!"
            set "TL!nt!=%%N"
            set st=0
          )
        )
      )
      if !cz!==0 if !st!==8 (
        if defined DIG_!c! (set "tok=!tok!!c!" & set cz=1) else if /i "!c!"=="e" (set "tok=!tok!e" & set "st=10" & set cz=1) else (
          set /a nt+=1
          set "TK!nt!=R"
          set "TV!nt!=!tok!"
          set "TL!nt!=%%N"
          set st=0
        )
      )
      if !cz!==0 if !st!==10 (
        set st=11
        set cz=1
        if "!c!"=="+" (set "tok=!tok!+") else if "!c!"=="-" (set "tok=!tok!-") else if defined DIG_!c! (set "tok=!tok!!c!") else (
          echo pc: line %%N: bad real number 1>&2
          set ERR=1
        )
      )
      if !cz!==0 if !st!==11 (
        if defined DIG_!c! (set "tok=!tok!!c!" & set cz=1) else (
          set /a nt+=1
          set "TK!nt!=R"
          set "TV!nt!=!tok!"
          set "TL!nt!=%%N"
          set st=0
        )
      )
      if !cz!==0 if !st!==7 (
        if defined HEX_!c! (set "tok=!tok!!c!" & set cz=1) else (
          set /a nt+=1
          set "TK!nt!=N"
          set "TV!nt!=0x!tok!"
          set "TL!nt!=%%N"
          set st=0
        )
      )
      if !cz!==0 if !st!==6 (
        if defined HEX_!c! (set "tok=!tok!!c!" & set cz=1) else if "!c!"=="$" (set "tok=0x" & set cz=1) else (
          set /a nt+=1, cv=tok
          set "TK!nt!=C"
          set "TV!nt!=!cv!"
          set "TL!nt!=%%N"
          set st=0
        )
      )
      if !cz!==0 if !st!==5 (
        set cz=1
        if "!c!"=="'" (
          if "!c2!"=="''" (
            set "tok=!tok!'"
            set skip=1
          ) else (
            set /a nt+=1
            set "TK!nt!=S"
            set "TV!nt!=!tok!"
            set "TL!nt!=%%N"
            set st=0
          )
        ) else set "tok=!tok!!c!"
      )
      if !cz!==0 if !st!==1 (
        set cz=1
        if "!c!"=="}" (
          set st=0
          if /i "!dtx!"=="$R+" set "DIRR=1"
          if /i "!dtx!"=="$R-" set "DIRR="
          if /i "!dtx:~0,6!"=="$mode " (
            set "DIRT="
            if /i "!dtx:~6!"=="tp" set "DIRT=1"
            if /i "!dtx:~6!"=="turbo" set "DIRT=1"
          )
        ) else set "dtx=!dtx!!c!"
      )
      if !cz!==0 if !st!==2 (
        set cz=1
        if "!c2!"=="*)" (
          set st=0
          set skip=1
        )
      )
      if !cz!==0 if !st!==0 (
        set "op="
        if "!c!"==" " (set "op=") else if "!c!"=="!TAB!" (set "op=") else if defined IDC_!c! (
          if defined DIG_!c! (set st=4) else (set st=3)
          set "tok=!c!"
        ) else if "!c!"=="'" (
          set st=5
          set "tok="
        ) else if "!c!"=="{" (
          set st=1
          set "dtx="
        ) else if "!c2!"=="(*" (
          set st=2
          set skip=1
        ) else if "!c2!"=="//" (set skip=99999) else if "!c!"=="#" (
          set st=6
          set "tok="
        ) else if "!c!"=="$" (
          set st=7
          set "tok="
        ) else if "!c2!"==":=" (set "op=:=" & set skip=1) else if "!c2!"=="<=" (set "op=<=" & set skip=1) else if "!c2!"==">=" (set "op=>=" & set skip=1) else if "!c2!"=="<>" (set "op=<>" & set skip=1) else if "!c2!"==".." (set "op=.." & set skip=1) else if "!c2!"=="(." (set "op=[" & set skip=1) else if "!c2!"==".)" (set "op=]" & set skip=1) else if "!c!"=="=" (set "op==") else if defined OPC_!c! (set "op=!c!") else (
          echo pc: line %%N: unexpected character "!c!" 1>&2
          set ERR=1
        )
        if defined op (
          set /a nt+=1
          set "TK!nt!=O"
          set "TV!nt!=!op!"
          set "TL!nt!=%%N"
        )
      )
    )
  )
  if !st!==5 (
    echo pc: line %%N: unterminated string 1>&2
    set ERR=1
    set st=0
  )
)
set /a nt+=1
set "TK!nt!=E"
set "TV!nt!=end of file"
set "TL!nt!=!NL!"
exit /b 0

rem ===========================================================================
rem Errors. A compile error prints a message and stops pc.bat at once
rem (a fatal syntax error unwinds every call level).
rem ===========================================================================
rem mktd: a private temporary folder for this compile (md is atomic, so two
rem compiles started in the same second cannot share it) -> PC_TD
:mktd
set "PC_TD=!TEMP!\pc_c!RANDOM!!RANDOM!"
md "!PC_TD!" 2>nul || goto :mktd
exit /b 0

:err
>&2 echo pc: line !tl!: %~1
if defined PC_TD rd /s /q "!PC_TD!" 2>nul
call :halt 2>nul
:halt
()
exit /b 1

rem ===========================================================================
rem Compiler entry. Generated code goes to stdout (redirected to the .bat).
rem Inside pc.bat the special characters of generated code come from variables:
rem   @B=!  @P=%  @Q="  @A=&  @R=)  @L=<  @G=>  @V=|  @C=^
rem ===========================================================================
:compile
set /a tp=0, dp=0, xsp=0, osp=0, nk=0, nsym=0, nty=12, nsc=1, sc=1, lev=0, tmpn=0, nproc=0, nws=0, JF=0
set "SCP1=0"
set "CP=G_"
set "CFR=!@P!SP!@P!"
set "VMP="
set "LW="
set "LK="
for %%T in ("1=INT=O=I" "2=BOOL=O=B" "3=CHAR=O=C" "4=STR=S=" "5=REAL=R=" "6=TEXT=F=") do for /f "tokens=1-4 delims==" %%a in (%%T) do (
  set "TT%%a=%%b"
  set "TC%%a=%%c"
  set "TO%%a=%%d"
)
set "TT8=INT"
set "TC8=O"
set "TO8=I"
set "TLO8=0"
set "THI8=255"
set "TT9=INT"
set "TC9=O"
set "TO9=I"
set "TLO9=0"
set "THI9=65535"
set "TT10=INT"
set "TC10=O"
set "TO10=I"
set "TLO10=-128"
set "THI10=127"
set "TT11=INT"
set "TC11=O"
set "TO11=I"
set "TLO11=-32768"
set "THI11=32767"
for %%T in ("1=4" "2=1" "3=1" "4=256" "5=16" "8=1" "9=2" "10=1" "11=2") do for /f "tokens=1,2 delims==" %%a in (%%T) do set "TSZ%%a=%%b"
set "TSG10=1"
set "TT12=INT"
set "TC12=O"
set "TO12=I"
set "TLO12=-32768"
set "THI12=32767"
set "TSZ12=2"
set "TSG12=1"
set "TW12=1"
set "TSG11=1"
set "TT7=SET"
set "TC7=T"
set "TEL7=1"
set "TC99=T"
set "TT99=SETL"
call :newsym input V 6
set "YSTD!ns!=I"
call :newsym output V 6
set "YSTD!ns!=O"
%ADV%
call :copylib PRO
call :program
exit /b 0

rem ctlemit: the :@ctlinit routine of the generated program (control chars)
:ctlemit
(
  echo(:@ctlinit
  if defined CTLA for /l %%N in (1,1,31) do set "CTL%%N=1"
  set "CTL9="
  set "CTL10="
  for /l %%N in (1,1,31) do if defined CTL%%N (
    if "%%N"=="13" (
      echo(for /f !@P!!@P!a in ('copy /z "!@P!~f0" nul'^) do (set "@C13=.!@P!!@P!a" !@A! set "@O!@P!!@P!a=13"!@R!
    ) else (
      set /a "ch1=%%N/16, ch2=%%N%%16"
      for %%A in (!ch1!) do for %%B in (!ch2!) do (
        set "hx=0123456789abcdef"
        set "hxa=!hx:~%%A,1!"
        set "hxb=!hx:~%%B,1!"
      )
      echo(for /f "delims=" !@P!!@P!a in ('!@P!SystemRoot!@P!\System32\forfiles.exe /p "!@P!~dp0." /m "!@P!~nx0" /c "cmd /c echo(0x!hxa!!hxb!"'^) do (set "@C%%N=.!@P!!@P!a" !@A! set "@O!@P!!@P!a=%%N"!@R!
    )
  )
  echo(set "@C10=.!@B!@LF!@B!"
  echo(exit /b 0
  exit /b 0
)

rem copylib NAME: copy the ::#NAME: lines of pc.bat to stdout verbatim.
:copylib
setlocal DisableDelayedExpansion
for /f "tokens=1* delims=:" %%A in ('%PC_FS% /b /c:"::#%~1:" "%PC_SELF%"') do echo(%%B
endlocal
exit /b 0

rem ===========================================================================
rem Program and blocks
rem ===========================================================================
:program
(
  if "!tk!!tv!"=="Kprogram" (
    %ADV%
    %ADV%
    if "!tk!!tv!"=="O(" (
      for /l %%_ in (1,1,64) do if not "!tk!!tv!"=="O)" %ADV%
      %ADV%
    )
    if "!tk!!tv!"=="O;" (%ADV%) else call :err "';' expected after program header"
  )
  if "!tk!!tv!"=="Kuses" (
    for /l %%_ in (1,1,64) do if not "!tk!!tv!"=="O;" %ADV%
    %ADV%
  )
  set "BLAB=MAIN"
  set "BSYM=0"
  call :block
  if not "!tk!!tv!"=="O." call :err "'.' expected at the end of the program"
  exit /b 0
)

rem block: declarations, then the body as one generated block.
rem In: BLAB (label), BSYM (procedure symbol, 0 for the program).
:block
set /a dp+=1
(
  set "bl%dp%=!BLAB!"
  set "SLB!sc!=!BLAB!"
  set "bs%dp%=!BSYM!"
  for /l %%_ in (1,1,16) do if "!tk!"=="K" if defined DECL_!tv! for /l %%_ in (1,1,16) do if "!tk!"=="K" if defined DECL_!tv! for /l %%_ in (1,1,16) do if "!tk!"=="K" if defined DECL_!tv! (
    if "!tk!!tv!"=="Kconst" (call :constdecl) else if "!tk!!tv!"=="Ktype" (call :typedecl) else if "!tk!!tv!"=="Kvar" (call :vardecl) else if "!tk!!tv!"=="Kprocedure" (call :procdecl) else if "!tk!!tv!"=="Kfunction" (call :procdecl) else if "!tk!!tv!"=="Kconstructor" (call :procdecl) else if "!tk!!tv!"=="Kdestructor" (call :procdecl) else if "!tk!!tv!"=="Klabel" (
      for /l %%_ in (1,1,64) do if not "!tk!!tv!"=="O;" (
        if "!tk!"=="N" set "LBL_!sc!_!tv!=1"
        %ADV%
      )
      %ADV%
    )
  )
  if not "!tk!!tv!"=="Kbegin" call :err "'begin' expected"
  if not "!bs%dp%!"=="0" for %%S in (!bs%dp%!) do if defined YG%%S (
    call :gbody %%S
    set /a dp-=1
    exit /b 0
  )
  set "vmq=0"
  if not "!bs%dp%!"=="0" for %%S in (!bs%dp%!) do call :recscan !YN%%S!
  if "!vmq!"=="1" (
    echo(:!bl%dp%!
    echo((
    call :vmblock !bs%dp%!
    echo(!@R!
    set /a dp-=1
    exit /b 0
  )
  echo(:!bl%dp%!
  echo((
  if not "!bs%dp%!"=="0" call :procentry !bs%dp%!
  for %%V in (!VL%sc%!) do call :varinit %%V
  for /l %%I in (1,1,!nic!) do if "!ICS%%I!"=="!sc!" echo(!IC%%I!
  if defined NEST!sc! echo(set "D!lev!=!CFR!"
  set "mw%dp%=!nws!"
  set "mt%dp%=!MOT!"
  if not "!bs%dp%!"=="0" for %%S in (!bs%dp%!) do if defined YMO%%S call :methenter %%S
  set /a "TOPDP=%dp%+2"
  set "LBP=!bl%dp%!"
  call :compound
  if not "!bs%dp%!"=="0" for %%S in (!bs%dp%!) do if defined YCON%%S echo(for !@P!!@P!# in (!@B!!CP!self!@B!^) do set "!@P!!@P!#_$vmt=!YMO%%S!"
  set "nws=!mw%dp%!"
  set "MOT=!mt%dp%!"
  if "!bs%dp%!"=="0" (
    echo(if defined OUT ^<nul set /p "=!@B!OUT!@B!"
    echo(exit /b 0
  ) else (
    for %%S in (!bs%dp%!) do call :retval %%S
    echo(exit /b 0
  )
  echo(!@R!
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem VM mode for self-recursive routines. The body becomes a dispatch loop of
rem segments "if !PC!==N for %%@ in (!SP!) do ( ... )" inside one block; a
rem recursive call pushes a frame and jumps to segment 1 without "call", so the
rem depth is not limited by cmd and a call costs one loop step.
rem ===========================================================================

rem ===========================================================================
rem Units. "uses X" with X.pas next to the program: the unit's tokens are
rem spliced into the declarations of the program (interface headings become
rem forward declarations, the initialization part becomes a routine called at
rem the start of the main body).
rem ===========================================================================
:units
(
  set "uu="
  for /l %%I in (1,1,64) do if not defined uu if %%I LSS !nt! (
    set "ux=!TK%%I!!TV%%I!"
    if "!ux!"=="Kuses" set "uu=%%I"
    for %%W in (Kconst Ktype Kvar Kprocedure Kfunction Kbegin) do if "!ux!"=="%%W" set "uu=0"
  )
  if not defined uu exit /b 0
  if "!uu!"=="0" exit /b 0
  set "un=0"
  set "uinit="
  set "ue=!uu!"
  set "ulst="
  for /l %%_ in (1,1,64) do for %%E in (!ue!) do if not "!TK%%E!!TV%%E!"=="O;" (
    if "!TK%%E!"=="I" set "ulst=!ulst! !TV%%E!"
    set /a ue+=1
  )
  set "mnt=!nt!"
  for %%U in (!ulst!) do call :unitload %%U
  if "!un!"=="0" exit /b 0
  rem the body of the main program: begin that matches the final end
  set /a "mb=mnt-2, gd=0"
  set "mbx="
  for /l %%_ in (1,1,16) do if not defined mbx for /l %%_ in (1,1,16) do if not defined mbx for /l %%_ in (1,1,16) do if not defined mbx (
    for %%Q in (!mb!) do set "ux=!TK%%Q!!TV%%Q!"
    if "!ux!"=="Kend" set /a gd+=1
    if "!ux!"=="Kbegin" set /a gd-=1
    if "!ux!"=="Kcase" set /a gd-=1
    if "!gd!"=="0" set "mbx=!mb!"
    set /a mb-=1
  )
  rem new token order
  set "nn=0"
  for /l %%I in (1,1,!ue!) do (
    set /a nn+=1
    for %%N in (!nn!) do (
      set "NK%%N=!TK%%I!"
      set "NV%%N=!TV%%I!"
      set "NL%%N=!TL%%I!"
    )
  )
  for /l %%I in (1,1,!un!) do (
    set /a nn+=1
    for %%N in (!nn!) do (
      set "NK%%N=!UK%%I!"
      set "NV%%N=!UV%%I!"
      set "NL%%N=!UL%%I!"
    )
  )
  set /a ue1=ue+1
  for /l %%I in (!ue1!,1,!mnt!) do (
    set /a nn+=1
    for %%N in (!nn!) do (
      set "NK%%N=!TK%%I!"
      set "NV%%N=!TV%%I!"
      set "NL%%N=!TL%%I!"
    )
    if "%%I"=="!mbx!" for %%P in (!uinit!) do (
      set /a nn+=1
      for %%N in (!nn!) do (
        set "NK%%N=I"
        set "NV%%N=%%P"
        set "NL%%N=!TL%%I!"
      )
      set /a nn+=1
      for %%N in (!nn!) do (
        set "NK%%N=O"
        set "NV%%N=;"
        set "NL%%N=!TL%%I!"
      )
    )
  )
  for /l %%I in (1,1,!nn!) do (
    set "TK%%I=!NK%%I!"
    set "TV%%I=!NV%%I!"
    set "TL%%I=!NL%%I!"
  )
  set "nt=!nn!"
  exit /b 0
)

rem uadd K V L: append a token to the unit stream
:uadd
(
  set /a un+=1
  set "UK!un!=%~1"
  set "UV!un!=%~2"
  set "UL!un!=%~3"
  exit /b 0
)

rem unitload NAME: lex NAME.pas (if it exists) and append its declarations
:unitload
set /a dp+=1
(
  if defined UDONE_%1 (
    set /a dp-=1
    exit /b 0
  )
  set "UDONE_%1=1"
  set "uf%dp%=!SRCDIR!%1.pas"
  if not exist "!uf%dp%!" (
    set /a dp-=1
    exit /b 0
  )
  set "NL=0"
  rem find /n turns LF-only lines into CRLF ones; set /p is !-safe
  set "uq%dp%=!PC_TD!\u%dp%.txt"
  %SystemRoot%\System32\find.exe /n /v "" < "!uf%dp%!" > "!uq%dp%!"
  for /f %%c in ('%SystemRoot%\System32\find.exe /c /v "" ^< "!uq%dp%!"') do set "NL=%%c"
  <"!uq%dp%!" (for /l %%i in (1,1,!NL!) do (
    set "L%%i="
    set /p "L%%i="
    if defined L%%i set "L%%i=!L%%i:*]=!"
  ))
  del "!uq%dp%!" 2>nul
  set "uw%dp%="
  set /a "ub%dp%=nt+1"
  set "LEXAPP=1"
  call :lex
  set "LEXAPP="
  set "uz%dp%=!nt!"
  for %%B in (!ub%dp%!) do if /i not "!TK%%B!!TV%%B!"=="Iunit" (
    set /a "nt=ub%dp%-1"
    set /a dp-=1
    exit /b 0
  )
  rem nested uses (interface and implementation) first
  for /l %%I in (!ub%dp%!,1,!uz%dp%!) do if "!TK%%I!!TV%%I!"=="Kuses" (
    set "uq%dp%=%%I"
    for /l %%_ in (1,1,64) do for %%E in (!uq%dp%!) do if not "!TK%%E!!TV%%E!"=="O;" (
      if "!TK%%E!"=="I" set "uw%dp%=!uw%dp%! !TV%%E!"
      set /a uq%dp%+=1
    )
  )
  for %%U in (!uw%dp%!) do call :unitload %%U
  rem the initialization part: scan back from the final end
  set /a "ui%dp%=uz%dp%-2, gd=0"
  set "ux%dp%="
  set "us%dp%="
  for /l %%_ in (1,1,16) do if not defined us%dp% for /l %%_ in (1,1,16) do if not defined us%dp% for /l %%_ in (1,1,16) do if not defined us%dp% (
    for %%Q in (!ui%dp%!) do set "ux=!TK%%Q!!TV%%Q!"
    if "!ux!"=="Kend" set /a gd+=1
    if "!ux!"=="Kbegin" set /a gd-=1
    if "!ux!"=="Kcase" set /a gd-=1
    if "!gd!"=="0" (
      set "ux%dp%=!ui%dp%!"
      set "us%dp%=1"
    )
    if /i "!ux!"=="Iinitialization" if "!gd!"=="1" (
      set "ux%dp%=!ui%dp%!"
      set "us%dp%=1"
    )
    if /i "!ux!"=="Iimplementation" set "us%dp%=1"
    if !ui%dp%! LEQ !ub%dp%! set "us%dp%=1"
    set /a ui%dp%-=1
  )
  if defined ux%dp% (set /a "ue%dp%=ux%dp%-1") else set /a "ue%dp%=uz%dp%-3"
  rem copy: interface (headings get forward) and implementation
  set "um%dp%=0"
  set "ug%dp%=0"
  set "up%dp%=0"
  set "uo%dp%=0"
  for /l %%I in (!ub%dp%!,1,!ue%dp%!) do (
    set "ux=!TK%%I!!TV%%I!"
    set "uc=1"
    if /i "!ux!"=="Iunit" set "uc=0"
    if /i "!ux!"=="Iinterface" (
      set "uc=0"
      set "um%dp%=1"
    )
    if /i "!ux!"=="Iimplementation" (
      set "uc=0"
      set "um%dp%=2"
    )
    if "!um%dp%!"=="0" set "uc=0"
    if "!ux!"=="Kuses" set "ug%dp%=1"
    if "!ug%dp%!"=="1" (
      set "uc=0"
      if "!ux!"=="O;" set "ug%dp%=2"
    )
    if "!ug%dp%!"=="2" set "ug%dp%=0"
    if "!uc!"=="1" (
      set /a un+=1
      for %%N in (!un!) do (
        set "UK%%N=!TK%%I!"
        set "UV%%N=!TV%%I!"
        set "UL%%N=!TL%%I!"
      )
      if "!um%dp%!"=="1" if not "!up%dp%!"=="0" (
        if "!ux!"=="O(" set /a upd+=1
        if "!ux!"=="O)" set /a upd-=1
        if "!ux!"=="O;" if "!upd!"=="0" (
          set "up%dp%=0"
          call :uadd I forward !TL%%I!
          call :uadd O ";" !TL%%I!
        )
      )
      rem method headings inside object/record types are not routines
      if "!um%dp%!"=="1" (
        if /i "!ux!"=="Iobject" set /a uo%dp%+=1
        if /i "!ux!"=="Krecord" set /a uo%dp%+=1
        if "!ux!"=="Kend" if not "!uo%dp%!"=="0" set /a uo%dp%-=1
      )
      if "!um%dp%!"=="1" if "!uo%dp%!"=="0" (
        set /a uj=%%I+1
        for %%J in (!uj!) do if "!TK%%J!"=="I" (
          if "!ux!"=="Kprocedure" (
            set "up%dp%=1"
            set "upd=0"
          )
          if "!ux!"=="Kfunction" (
            set "up%dp%=1"
            set "upd=0"
          )
        )
      )
    )
  )
  if defined ux%dp% (
    set "UNAME=%1"
    set "uinit=!uinit! __init%1"
    call :uadd K procedure 0
    call :uadd I __init%1 0
    call :uadd O ";" 0
    set /a "uy%dp%=ux%dp%+1, uh%dp%=uz%dp%-3"
    call :uadd K begin 0
    for /l %%I in (!uy%dp%!,1,!uh%dp%!) do (
      set /a un+=1
      for %%N in (!un!) do (
        set "UK%%N=!TK%%I!"
        set "UV%%N=!TV%%I!"
        set "UL%%N=!TL%%I!"
      )
    )
    call :uadd K end 0
    call :uadd O ";" 0
  )
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem cgscan: token pre-pass that finds groups of mutually recursive sibling
rem routines. For declaration occurrence k (in token order): PDK<k> = key of
rem the routine. For a key in a group: GRP<key> = group, GE<key> = entry
rem segment. GN<g> = routines with a body, GM<g> = members, GK<g> = keys.
rem ===========================================================================
:cgscan
(
  set /a "po=0, kn=0, cs=0"
  for /l %%I in (1,1,!nt!) do (
    set "ck=!TK%%I!"
    set "cv=!TV%%I!"
    set "ct="
    if !cs! GTR 0 for %%C in (!cs!) do set "ct=!CST%%C!"
    set /a cn=%%I+1
    for %%N in (!cn!) do (
      set "cnk=!TK%%N!"
      set "cnv=!TV%%N!"
    )
    set "cdecl=0"
    if "!ck!!cv!"=="Kprocedure" set "cdecl=1"
    if "!ck!!cv!"=="Kfunction" set "cdecl=1"
    if "!cdecl!"=="1" if not "!cnk!"=="I" set "cdecl=0"
    if "!cdecl!"=="1" if "!ct!"=="B" set "cdecl=0"
    if "!cdecl!"=="1" if "!ct!"=="H" set "cdecl=0"
    if "!cdecl!"=="1" (
      set /a po+=1
      set "cpar=0"
      if !cs! GTR 0 for %%C in (!cs!) do set "cpar=!CSK%%C!"
      set "ckey="
      for %%N in (!cnv!) do for %%P in (!cpar!) do set "ckey=!KEY_%%P_%%N!"
      if not defined ckey (
        set /a kn+=1
        set "ckey=!kn!"
        for %%N in (!cnv!) do for %%P in (!cpar!) do set "KEY_%%P_%%N=!kn!"
        set "KPA!kn!=!cpar!"
        set "KNM!kn!=!cnv!"
      )
      set "PDK!po!=!ckey!"
      set /a cs+=1
      for %%C in (!cs!) do (
        set "CSK%%C=!ckey!"
        set "CST%%C=H"
        set "CSD%%C=0"
      )
    ) else if "!ct!"=="H" (
      for %%C in (!cs!) do (
        if "!ck!!cv!"=="O(" set /a CSD%%C+=1
        if "!ck!!cv!"=="O)" set /a CSD%%C-=1
        if "!ck!!cv!"=="O;" if "!CSD%%C!"=="0" (
          set "CST%%C=D"
          if /i "!cnk!!cnv!"=="Iforward" set /a cs-=1
          if /i "!cnk!!cnv!"=="Iexternal" set /a cs-=1
        )
      )
    ) else if "!ct!"=="D" (
      if "!ck!!cv!"=="Kbegin" for %%C in (!cs!) do (
        set "CST%%C=B"
        set "CSD%%C=1"
        set "KB!CSK%%C!=1"
      )
    ) else if "!ct!"=="B" (
      for %%C in (!cs!) do (
        if "!ck!!cv!"=="Kbegin" set /a CSD%%C+=1
        if "!ck!!cv!"=="Kgoto" set "NLG=1"
        if "!ck!!cv!"=="Kcase" set /a CSD%%C+=1
        if "!ck!!cv!"=="Kend" (
          set /a CSD%%C-=1
          if "!CSD%%C!"=="0" set /a cs-=1
        )
        if "!ck!"=="I" for %%K in (!CSK%%C!) do if not defined KRS_%%K_!cv! (
          set "KRS_%%K_!cv!=1"
          set "KR%%K=!KR%%K! !cv!"
        )
      )
    )
  )
  rem edges between siblings
  for /l %%P in (1,1,!kn!) do for %%A in (!KPA%%P!) do for %%N in (!KR%%P!) do if defined KEY_%%A_%%N (
    for %%Q in (!KEY_%%A_%%N!) do set "E_%%P_%%Q=1"
  )
  rem transitive closure (only routines that call a sibling)
  set "cgl="
  for /l %%P in (1,1,!kn!) do (
    set "cgx="
    for /l %%Q in (1,1,!kn!) do if defined E_%%P_%%Q set "cgx=1"
    if defined cgx set "cgl=!cgl! %%P"
  )
  for %%K in (!cgl!) do for %%I in (!cgl!) do if defined E_%%I_%%K for %%J in (!cgl!) do if defined E_%%K_%%J set "E_%%I_%%J=1"
  rem groups: mutual reachability between different routines
  set "ng=0"
  for %%I in (!cgl!) do if not defined GRP%%I (
    set "cgm="
    for %%J in (!cgl!) do if not "%%I"=="%%J" if defined E_%%I_%%J if defined E_%%J_%%I set "cgm=!cgm! %%J"
    if defined cgm (
      set /a ng+=1
      set "GK!ng!=%%I!cgm!"
      set "cge=0"
      set "cgb=0"
      for %%J in (%%I!cgm!) do (
        set /a cge+=1
        set "GRP%%J=!ng!"
        set "GE%%J=!cge!"
        if defined KB%%J set /a cgb+=1
      )
      set "GM!ng!=!cge!"
      set "GN!ng!=!cgb!"
    )
  )
  exit /b 0
)

rem recscan NAME: is NAME called inside the body that starts at the current
rem token? -> vmq=1 (0 when the body uses goto/labels)
:recscan
(
  set "vmq=0"
  set "vgo=0"
  set "gnd=0"
  set "gnq=!tp!"
  set "gnz=0"
  for /l %%_ in (1,1,16) do if "!gnz!"=="0" for /l %%_ in (1,1,16) do if "!gnz!"=="0" for /l %%_ in (1,1,16) do if "!gnz!"=="0" (
    for %%Q in (!gnq!) do (
      set "gnk=!TK%%Q!"
      set "gnv=!TV%%Q!"
    )
    set /a gnq1=gnq+1
    for %%Q in (!gnq1!) do set "gnn=!TK%%Q!!TV%%Q!"
    if "!gnk!"=="I" if /i "!gnv!"=="%~1" if not "!gnn!"=="O:=" set "vmq=1"
    if "!gnk!!gnv!"=="Kgoto" set "vgo=1"
    if "!gnk!"=="N" if "!gnn!"=="O:" set "vgo=1"
    if "!gnk!!gnv!"=="Kbegin" set /a gnd+=1
    if "!gnk!!gnv!"=="Kcase" set /a gnd+=1
    if "!gnk!!gnv!"=="Krecord" set /a gnd+=1
    if "!gnk!!gnv!"=="Kend" (
      set /a gnd-=1
      if !gnd! LEQ 0 set "gnz=1"
    )
    if "!gnk!"=="E" set "gnz=1"
    set /a gnq+=1
  )
  if "!vgo!"=="1" set "vmq=0"
  exit /b 0
)

rem needcfg: must the statement at the current token be split into segments?
rem (it calls the routine itself, contains exit, or break/continue of a
rem segmented loop) -> ncf=1
:needcfg
(
  set "ncf=0"
  set "gnd=0"
  set "gnq=!tp!"
  set "gnz=0"
  for /l %%_ in (1,1,16) do if "!gnz!"=="0" for /l %%_ in (1,1,16) do if "!gnz!"=="0" for /l %%_ in (1,1,16) do if "!gnz!"=="0" (
    for %%Q in (!gnq!) do (
      set "gnk=!TK%%Q!"
      set "gnv=!TV%%Q!"
    )
    set /a gnq1=gnq+1
    for %%Q in (!gnq1!) do set "gnn=!TK%%Q!!TV%%Q!"
    if "!gnk!"=="I" (
      if defined VMGN_!gnv! if not "!gnn!"=="O:=" set "ncf=1"
      if /i "!gnv!"=="exit" set "ncf=1"
      if defined VBRK if /i "!gnv!"=="break" set "ncf=1"
      if defined VBRK if /i "!gnv!"=="continue" set "ncf=1"
    )
    if "!gnk!!gnv!"=="Kbegin" set /a gnd+=1
    if "!gnk!!gnv!"=="Kcase" set /a gnd+=1
    if "!gnk!!gnv!"=="Krecord" set /a gnd+=1
    if "!gnk!!gnv!"=="Krepeat" set /a gnd+=1
    if "!gnk!!gnv!"=="Kend" set /a gnd-=1
    if "!gnk!!gnv!"=="Kuntil" set /a gnd-=1
    if "!gnk!"=="E" set "gnz=1"
    if !gnd! LSS 0 set "gnz=1"
    if !gnd!==0 if "!gnk!!gnv!"=="O;" set "gnz=1"
    set /a gnq+=1
  )
  exit /b 0
)

rem vseg N: close the current segment and open segment N
:vseg
(
  echo(rem.
  echo(!@R!
  echo(if !@B!!VPC!!@B!==%1 for !@P!!@P!@ in (!@B!SP!@B!^) do (
  if defined NEST!sc! echo(set "D!lev!=!@P!!@P!@"
  exit /b 0
)

rem vret: return from the current activation of the VM routine
:vret
(
  for %%S in (!VMP!) do call :retval %%S
  echo(set /a "SP=!CFR!-1"
  echo(if !@B!SP!@B! LSS !@P!SP!@P! (set "!VRV!=0"!@R! else for !@P!!@P!@ in (!@B!SP!@B!^) do set "!VPC!=!@B!F!@P!!@P!@_$c!@B!"
  exit /b 0
)

rem gbody SYM: body of a member of a mutually recursive group: its segments go
rem to the group file; after the last member the group block is emitted.
:gbody
set /a dp+=1
(
  set "gg%dp%=!YG%1!"
  for %%G in (!gg%dp%!) do (
    if not defined GF%%G (
      set "GF%%G=!PC_TD!\g%%G.txt"
      break>"!GF%%G!"
    )
    if not defined GV%%G set "GV%%G=!GM%%G!"
    set "hf%dp%=!GF%%G!"
  )
  call :gseg %1 >> "!hf%dp%!"
  for %%G in (!gg%dp%!) do (
    set /a GN%%G-=1
    if !GN%%G! LEQ 0 call :gemit %%G
  )
  set /a dp-=1
  exit /b 0
)

rem gseg SYM: the segments of one group member
:gseg
set /a dp+=1
(
  set "vo%dp%=!VMP!"
  set "vn%dp%=!VMN!"
  set "vf%dp%=!CFR!"
  set "vp%dp%=!CP!"
  set "vu%dp%=!VPC!"
  set "vr%dp%=!VRV!"
  set "vs%dp%=!vsn!"
  set "vk%dp%=!VBRK!"
  set "vc%dp%=!VCNT!"
  set "vg%dp%=!VMGR!"
  set "VMP=%1"
  set "VMN=!YN%1!"
  set "VMGR=!YG%1!"
  set "CFR=!@P!!@P!@"
  set "CP=F!CFR!_"
  set "VPC=F!@P!SP!@P!_$P"
  set "VRV=F!@P!SP!@P!_$v"
  for %%G in (!VMGR!) do set "vsn=!GV%%G!"
  set "VBRK="
  set "VCNT="
  for %%G in (!VMGR!) do for %%K in (!GK%%G!) do for %%N in (!KNM%%K!) do set "VMGN_%%N=1"
  echo(if !@B!!VPC!!@B!==!YE%1! for !@P!!@P!@ in (!@B!SP!@B!^) do (
  if defined NEST!sc! echo(set "D!lev!=!@P!!@P!@"
  call :procentry %1
  for %%V in (!VL%sc%!) do call :varinit %%V
  for /l %%I in (1,1,!nic!) do if "!ICS%%I!"=="!sc!" (
    set "icx=!IC%%I:%%SP%%=%%%%@!"
    echo(!icx!
  )
  call :ccompound
  call :vret
  echo(rem.
  echo(!@R!
  for %%G in (!VMGR!) do (
    set "GV%%G=!vsn!"
    for %%K in (!GK%%G!) do for %%N in (!KNM%%K!) do set "VMGN_%%N="
  )
  set "VMP=!vo%dp%!"
  set "VMN=!vn%dp%!"
  set "CFR=!vf%dp%!"
  set "CP=!vp%dp%!"
  set "VPC=!vu%dp%!"
  set "VRV=!vr%dp%!"
  set "vsn=!vs%dp%!"
  set "VBRK=!vk%dp%!"
  set "VCNT=!vc%dp%!"
  set "VMGR=!vg%dp%!"
  set /a dp-=1
  exit /b 0
)

rem gemit G: entry stubs of the members and the shared dispatch block
:gemit
(
  for %%K in (!GK%1!) do if defined GX%%K (
    echo(:!GX%%K!
    echo(set "@VE=!GE%%K!"
    echo(goto :G%1
  )
  echo(:G%1
  echo((
  echo(set "F!@P!SP!@P!_$v=1"
  echo(set "F!@P!SP!@P!_$P=!@B!@VE!@B!"
  set "vh="
  for /l %%_ in (1,1,8) do set "vh=!vh!for /l !@P!!@P!_ in (1,1,16^) do if !@B!F!@P!SP!@P!_$v!@B!==1 "
  echo(!vh!(
  type "!GF%1!"
  echo(!@R!
  echo(exit /b 0
  echo(!@R!
  del "!GF%1!" 2>nul
  exit /b 0
)

rem vmblock: body of a VM routine (called from :block at 'begin')
:vmblock
set /a dp+=1
(
  set "vo%dp%=!VMP!"
  set "vn%dp%=!VMN!"
  set "vf%dp%=!CFR!"
  set "vp%dp%=!CP!"
  set "vu%dp%=!VPC!"
  set "vr%dp%=!VRV!"
  set "vs%dp%=!vsn!"
  set "vk%dp%=!VBRK!"
  set "vc%dp%=!VCNT!"
  set "vg%dp%=!VMGR!"
  set "VMGR="
  set "VMP=%1"
  set "VMN=!YN%1!"
  set "CFR=!@P!!@P!@"
  set "CP=F!CFR!_"
  set "VPC=F!@P!SP!@P!_$P"
  set "VRV=F!@P!SP!@P!_$v"
  set "vsn=1"
  set "VMGN_!VMN!=1"
  set "VBRK="
  set "VCNT="
  echo(set "!VRV!=1"
  echo(set "!VPC!=1"
  set "vh="
  for /l %%_ in (1,1,8) do set "vh=!vh!for /l !@P!!@P!_ in (1,1,16^) do if !@B!!VRV!!@B!==1 "
  echo(!vh!(
  echo(if !@B!!VPC!!@B!==1 for !@P!!@P!@ in (!@B!SP!@B!^) do (
  if defined NEST!sc! echo(set "D!lev!=!@P!!@P!@"
  call :procentry %1
  for %%V in (!VL%sc%!) do call :varinit %%V
  for /l %%I in (1,1,!nic!) do if "!ICS%%I!"=="!sc!" (
    set "icx=!IC%%I:%%SP%%=%%%%@!"
    echo(!icx!
  )
  call :ccompound
  call :vret
  echo(rem.
  echo(!@R!
  echo(!@R!
  echo(exit /b 0
  set "VMGN_!VMN!="
  set "VMGR=!vg%dp%!"
  set "VMP=!vo%dp%!"
  set "VMN=!vn%dp%!"
  set "CFR=!vf%dp%!"
  set "CP=!vp%dp%!"
  set "VPC=!vu%dp%!"
  set "VRV=!vr%dp%!"
  set "vsn=!vs%dp%!"
  set "VBRK=!vk%dp%!"
  set "VCNT=!vc%dp%!"
  set /a dp-=1
  exit /b 0
)

:ccompound
(
  if not "!tk!!tv!"=="Kbegin" call :err "'begin' expected"
  %ADV%
  call :cstmtlist
  if not "!tk!!tv!"=="Kend" call :err "'end' expected but '!tv!' found"
  %ADV%
  exit /b 0
)

:cstmtlist
(
  call :cstmt
  for /l %%_ in (1,1,16) do if "!tk!!tv!"=="O;" for /l %%_ in (1,1,16) do if "!tk!!tv!"=="O;" for /l %%_ in (1,1,16) do if "!tk!!tv!"=="O;" (
    %ADV%
    call :cstmt
  )
  exit /b 0
)

rem cstmt: a statement of a VM routine
:cstmt
set /a dp+=1
(
  set "cv%dp%=!tmpn!"
  call :needcfg
  if "!ncf!"=="0" (call :stmt) else if "!tk!"=="K" (
    if "!tv!"=="begin" (call :ccompound) else if "!tv!"=="if" (call :c_if) else if "!tv!"=="while" (call :c_while) else if "!tv!"=="repeat" (call :c_repeat) else if "!tv!"=="for" (call :c_for) else if "!tv!"=="case" (call :c_case) else if "!tv!"=="with" (call :c_with) else call :stmt
  ) else if /i "!tk!!tv!"=="Iexit" (call :c_exit) else if /i "!tk!!tv!"=="Ibreak" (call :c_jump !VBRK!) else if /i "!tk!!tv!"=="Icontinue" (call :c_jump !VCNT!) else call :stmt
  set "tmpn=!cv%dp%!"
  set /a dp-=1
  exit /b 0
)

:c_exit
(
  %ADV%
  if "!tk!!tv!"=="O(" (
    %ADV%
    call :expr
    %POP%
    for %%S in (!VMP!) do call :convert !YR%%S!
    for %%S in (!VMP!) do for %%C in (!YR%%S!) do if "!TC%%C!"=="O" (echo(set /a "!CP!$r=!xv!") else echo(set "!CP!$r=!xv!"
    %ADV%
  )
  call :vret
  set /a vsn+=1
  call :vseg !vsn!
  exit /b 0
)

rem c_jump LABEL: break / continue inside a segmented loop
:c_jump
(
  %ADV%
  echo(set "!VPC!=%1"
  set /a vsn+=1
  call :vseg !vsn!
  exit /b 0
)

:c_if
set /a dp+=1
(
  %ADV%
  call :cond
  if not "!tk!!tv!"=="Kthen" call :err "'then' expected"
  %ADV%
  set /a "vsn+=3, va%dp%=vsn-2, vb%dp%=vsn-1, vx%dp%=vsn"
  echo(if !ct! NEQ 0 (set "!VPC!=!va%dp%!"!@R! else set "!VPC!=!vb%dp%!"
  call :vseg !va%dp%!
  call :cstmt
  echo(set "!VPC!=!vx%dp%!"
  call :vseg !vb%dp%!
  if "!tk!!tv!"=="Kelse" (
    %ADV%
    call :cstmt
  )
  echo(set "!VPC!=!vx%dp%!"
  call :vseg !vx%dp%!
  set /a dp-=1
  exit /b 0
)

:c_while
set /a dp+=1
(
  %ADV%
  set /a "vsn+=3, va%dp%=vsn-2, vb%dp%=vsn-1, vx%dp%=vsn"
  echo(set "!VPC!=!va%dp%!"
  call :vseg !va%dp%!
  call :cond
  if not "!tk!!tv!"=="Kdo" call :err "'do' expected"
  %ADV%
  echo(if !ct!==0 (set "!VPC!=!vx%dp%!"!@R! else set "!VPC!=!vb%dp%!"
  call :vseg !vb%dp%!
  set "vk%dp%=!VBRK!"
  set "vc%dp%=!VCNT!"
  set "VBRK=!vx%dp%!"
  set "VCNT=!va%dp%!"
  call :cstmt
  set "VBRK=!vk%dp%!"
  set "VCNT=!vc%dp%!"
  echo(set "!VPC!=!va%dp%!"
  call :vseg !vx%dp%!
  set /a dp-=1
  exit /b 0
)

:c_repeat
set /a dp+=1
(
  %ADV%
  set /a "vsn+=3, va%dp%=vsn-2, vb%dp%=vsn-1, vx%dp%=vsn"
  echo(set "!VPC!=!va%dp%!"
  call :vseg !va%dp%!
  set "vk%dp%=!VBRK!"
  set "vc%dp%=!VCNT!"
  set "VBRK=!vx%dp%!"
  set "VCNT=!vb%dp%!"
  call :cstmtlist
  set "VBRK=!vk%dp%!"
  set "VCNT=!vc%dp%!"
  if not "!tk!!tv!"=="Kuntil" call :err "'until' expected"
  %ADV%
  echo(set "!VPC!=!vb%dp%!"
  call :vseg !vb%dp%!
  call :cond
  echo(if !ct! NEQ 0 (set "!VPC!=!vx%dp%!"!@R! else set "!VPC!=!va%dp%!"
  call :vseg !vx%dp%!
  set /a dp-=1
  exit /b 0
)

:c_for
set /a dp+=1
(
  %ADV%
  call :desig
  if not "!dd!"=="0" call :err "simple variable expected as for-loop counter"
  set "vn%dp%=!dn!"
  if not "!tk!!tv!"=="O:=" call :err "':=' expected"
  %ADV%
  call :expr
  %POP%
  echo(set /a "!vn%dp%!=!xv!"
  set "vo%dp%=GTR"
  set "vi%dp%=+"
  if "!tk!!tv!"=="Kdownto" (
    set "vo%dp%=LSS"
    set "vi%dp%=-"
  ) else if not "!tk!!tv!"=="Kto" call :err "'to' expected"
  %ADV%
  call :expr
  %POP%
  %TMP%
  set "vt%dp%=!tn!"
  echo(set /a "!tn!=!xv!"
  if not "!tk!!tv!"=="Kdo" call :err "'do' expected"
  %ADV%
  set /a "vsn+=4, va%dp%=vsn-3, vb%dp%=vsn-2, vc%dp%=vsn-1, vx%dp%=vsn"
  echo(set "!VPC!=!va%dp%!"
  call :vseg !va%dp%!
  echo(if !@B!!vn%dp%!!@B! !vo%dp%! !@B!!vt%dp%!!@B! (set "!VPC!=!vx%dp%!"!@R! else set "!VPC!=!vb%dp%!"
  call :vseg !vb%dp%!
  set "vk%dp%=!VBRK!"
  set "vj%dp%=!VCNT!"
  set "VBRK=!vx%dp%!"
  set "VCNT=!vc%dp%!"
  call :cstmt
  set "VBRK=!vk%dp%!"
  set "VCNT=!vj%dp%!"
  echo(set "!VPC!=!vc%dp%!"
  call :vseg !vc%dp%!
  echo(set /a "!vn%dp%!!vi%dp%!=1"
  echo(set "!VPC!=!va%dp%!"
  call :vseg !vx%dp%!
  set /a dp-=1
  exit /b 0
)

:c_case
set /a dp+=1
(
  %ADV%
  call :expr
  %POP%
  %TMP%
  set "vs%dp%=!tn!"
  echo(set /a "!tn!=!xv!"
  if not "!tk!!tv!"=="Kof" call :err "'of' expected"
  %ADV%
  %TMP%
  set "vm%dp%=!tn!"
  set /a "vsn+=1, vx%dp%=vsn"
  for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kend" if not "!tk!!tv!"=="Kelse" if not "!tk!!tv!"=="Iotherwise" for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kend" if not "!tk!!tv!"=="Kelse" if not "!tk!!tv!"=="Iotherwise" (
    echo(set "!vm%dp%!=0"
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O:" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O:" (
      call :expr
      %POP%
      %IFOP%
      set "vl_=!io!"
      if "!tk!!tv!"=="O.." (
        %ADV%
        call :expr
        %POP%
        %IFOP%
        echo(if !@B!!vs%dp%!!@B! GEQ !vl_! if !@B!!vs%dp%!!@B! LEQ !io! set "!vm%dp%!=1"
      ) else echo(if !@B!!vs%dp%!!@B! EQU !vl_! set "!vm%dp%!=1"
      if "!tk!!tv!"=="O," %ADV%
    )
    %ADV%
    set /a "vsn+=2, va%dp%=vsn-1, vb%dp%=vsn"
    echo(if !@B!!vm%dp%!!@B!==1 (set "!VPC!=!va%dp%!"!@R! else set "!VPC!=!vb%dp%!"
    call :vseg !va%dp%!
    call :cstmt
    echo(set "!VPC!=!vx%dp%!"
    call :vseg !vb%dp%!
    if "!tk!!tv!"=="O;" %ADV%
  )
  if "!tk!!tv!"=="Kelse" (
    set "tk=I"
    set "tv=otherwise"
  )
  if /i "!tk!!tv!"=="Iotherwise" (
    %ADV%
    call :cstmtlist
  )
  echo(set "!VPC!=!vx%dp%!"
  call :vseg !vx%dp%!
  if not "!tk!!tv!"=="Kend" call :err "'end' expected after case"
  %ADV%
  set /a dp-=1
  exit /b 0
)

:c_with
set /a dp+=1
(
  set "wn%dp%=!nws!"
  for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kdo" (
    %ADV%
    call :desig
    set /a nws+=1
    if "!dd!"=="1" (
      %TMP%
      echo(set "!tn!=!@B!!dn!!@B!"
      set "WSN!nws!=!tn!"
    ) else set "WSN!nws!=!dn!"
    set "WSD!nws!=!dd!"
    set "WST!nws!=!dt!"
  )
  %ADV%
  call :cstmt
  set "nws=!wn%dp%!"
  set /a dp-=1
  exit /b 0
)

rem retval SYM: emit the hand-over of the function result (composites go
rem through the global area @RVC)
:retval
(
  set "rvt=!YR%1!"
  if not "!rvt!"=="0" for %%C in (!rvt!) do (
    set "rvc=!TC%%C!"
    if "!rvc!"=="A" (
      set "ecd=@RVC" & set "ecs=!CP!$r" & set "ect=!rvt!"
      call :emitcopy
    ) else if "!rvc!"=="C" (
      set "ecd=@RVC" & set "ecs=!CP!$r" & set "ect=!rvt!"
      call :emitcopy
    ) else echo(set "RV=!@B!!CP!$r!@B!"
  )
  exit /b 0
)

rem procentry SYM: copy the arguments A1..An into the new frame.
:procentry
(
  for /l %%I in (1,1,!YA%1!) do (
    set "pa=!YA%1_%%I!"
    for %%P in (!pa!) do (
      set "pn=!CP!!YN%%P!"
      set "pt=!YT%%P!"
      if "!YK%%P!"=="P" (
        echo(set "!pn!=!@B!A%%I!@B!"
        for %%C in (!pt!) do if "!TOP%%C!"=="1" echo(set "!pn!#n=!@B!A%%In!@B!"
        for %%C in (!pt!) do if defined TCL%%C (
          for %%L in (!TCL%%C!) do echo(set "!CP!!YN%%L!=!@B!A%%Il!@B!"
          for %%H in (!TCH%%C!) do echo(set /a "!CP!!YN%%H!=A%%Il+A%%In-1"
        )
      ) else (
        for %%C in (!pt!) do set "pc=!TC%%C!"
        set "ecd=!pn!"
        set "ecs=!@B!A%%I!@B!"
        set "ect=!pt!"
        if "!pc!"=="A" (call :emitcopy) else if "!pc!"=="C" (call :emitcopy) else echo(set "!pn!=!@B!A%%I!@B!"
      )
    )
  )
  if not "!YR%1!"=="0" echo(set "!CP!$r=0"
  exit /b 0
)

rem varinit SYM: scalar variables start as 0 / empty string.
:varinit
(
  set "vt=!YT%1!"
  for %%C in (!vt!) do set "vc=!TC%%C!"
  if "!vc!"=="O" echo(set "!CP!!YN%1!=0"
  if "!vc!"=="R" echo(set "!CP!!YN%1!=0:0"
  if "!vc!"=="S" echo(set "!CP!!YN%1!="
  if "!vc!"=="T" echo(set "!CP!!YN%1!= "
  exit /b 0
)

rem ===========================================================================
rem Symbols. Y<scope>_<name>=id; YK kind (V var, P var-param, C const, T type,
rem F procedure/function, E enum const), YT type, YL level, YN name,
rem YV const value, YQ const quality, YX label, YA param count, YR result type.
rem ===========================================================================
rem newsym NAME KIND TYPE -> ns (symbol id) in the current scope.
:newsym
(
  set /a nsym+=1
  set "ns=!nsym!"
  set "Y!sc!_%~1=!nsym!"
  set "YK!nsym!=%~2"
  set "YT!nsym!=%~3"
  set "YL!nsym!=!lev!"
  set "YN!nsym!=%~1"
  set "YR!nsym!=0"
  exit /b 0
)

rem lookup NAME -> fs (symbol id or empty), walking the scope chain.
:lookup
(
  set "fs="
  set "ls=!sc!"
  for /l %%_ in (1,1,32) do if not defined fs if not "!ls!"=="0" (
    if defined Y!ls!_%~1 (for %%S in (!ls!) do set "fs=!Y%%S_%~1!") else for %%S in (!ls!) do set "ls=!SCP%%S!"
  )
  exit /b 0
)

rem pfx LEVEL -> px, the frame prefix of a variable declared at LEVEL.
:pfx
(
  if "%1"=="0" (set "px=G_") else if "%1"=="!lev!" (set "px=F!CFR!_") else set "px=F!@P!D%1!@P!_"
  exit /b 0
)

rem ===========================================================================
rem Declarations
rem ===========================================================================
:constdecl
(
  %ADV%
  for /l %%_ in (1,1,16) do if "!tk!"=="I" for /l %%_ in (1,1,16) do if "!tk!"=="I" (
    set "cn=!tv!"
    %ADV%
    if "!tk!!tv!"=="O:" (call :typedconst) else (
      if not "!tk!!tv!"=="O=" call :err "'=' expected in constant declaration"
      %ADV%
      call :expr
      %POP%
      if not "!xq!"=="c" call :err "constant expression expected"
      call :newsym !cn! C !xt!
      set "YV!ns!=!xv!"
      if not "!tk!!tv!"=="O;" call :err "';' expected"
      %ADV%
    )
  )
  exit /b 0
)

rem typed constant (Turbo Pascal): an initialized variable.
:typedconst
(
  %ADV%
  call :ptype
  set "tct=!rt!"
  call :newsym !cn! V !rt!
  set "VL!sc!=!VL%sc%! !ns!"
  if not "!tk!!tv!"=="O=" call :err "'=' expected in typed constant"
  %ADV%
  set "tcs=!ns!"
  set "pl=!lev!" & %PFX%
  set "IV!sc!=!IV%sc%! !ns!"
  set "tcname=!px!!cn!"
  call :tcinit !tct!
  if not "!tk!!tv!"=="O;" call :err "';' expected"
  %ADV%
  exit /b 0
)

rem tcinit TYPE (name in tcname): parse a constant initializer, store it as IC lines.
:tcinit
set /a dp+=1
(
  set "qn%dp%=!tcname!"
  set "qt%dp%=%1"
  for %%C in (%1) do set "qc%dp%=!TC%%C!"
  if "!qc%dp%!"=="A" (
    if not "!tk!!tv!"=="O(" call :err "'(' expected in array constant"
    %ADV%
    for %%C in (%1) do (
      set /a "qlo%dp%=0, qhi%dp%=THI%%C-TLO%%C"
      set "qel%dp%=!TEL%%C!"
    )
    for /l %%I in (0,1,!qhi%dp%!) do (
      set "tcname=!qn%dp%!_%%I"
      call :tcinit !qel%dp%!
      if "!tk!!tv!"=="O," %ADV%
    )
    if not "!tk!!tv!"=="O)" call :err "')' expected in array constant"
    %ADV%
  ) else if "!qc%dp%!"=="C" (
    if not "!tk!!tv!"=="O(" call :err "'(' expected in record constant"
    %ADV%
    for /l %%_ in (1,1,8) do if "!tk!"=="I" for /l %%_ in (1,1,8) do if "!tk!"=="I" (
      set "qf%dp%=!tv!"
      %ADV%
      %ADV%
      for %%C in (%1) do for %%F in (!qf%dp%!) do set "qft%dp%=!TF%%C_%%F!"
      set "tcname=!qn%dp%!_!qf%dp%!"
      call :tcinit !qft%dp%!
      if "!tk!!tv!"=="O;" %ADV%
    )
    if not "!tk!!tv!"=="O)" call :err "')' expected in record constant"
    %ADV%
  ) else (
    call :expr
    %POP%
    call :convert %1
    set /a nic+=1
    if "!qc%dp%!"=="S" (set "IC!nic!=set "!qn%dp%!=!xv!"") else set "IC!nic!=set "!qn%dp%!=!xv!""
    set "ICS!nic!=!sc!"
  )
  set /a dp-=1
  exit /b 0
)

:typedecl
(
  %ADV%
  for /l %%_ in (1,1,16) do if "!tk!"=="I" for /l %%_ in (1,1,16) do if "!tk!"=="I" (
    set "tdn=!tv!"
    %ADV%
    if not "!tk!!tv!"=="O=" call :err "'=' expected in type declaration"
    %ADV%
    call :newsym !tdn! T 0
    set "tds=!ns!"
    call :ptype
    set "YT!tds!=!rt!"
    if not "!tk!!tv!"=="O;" call :err "';' expected"
    %ADV%
  )
  exit /b 0
)

:vardecl
(
  %ADV%
  for /l %%_ in (1,1,16) do if "!tk!"=="I" for /l %%_ in (1,1,16) do if "!tk!"=="I" (
    set "vnl="
    for /l %%_ in (1,1,8) do if "!tk!"=="I" for /l %%_ in (1,1,8) do if "!tk!"=="I" (
      set "vnl=!vnl! !tv!"
      %ADV%
      if "!tk!!tv!"=="O," %ADV%
    )
    if not "!tk!!tv!"=="O:" call :err "':' expected in variable declaration"
    %ADV%
    call :ptype
    set "vab="
    if /i "!tk!!tv!"=="Iabsolute" (
      %ADV%
      if not "!tk!"=="I" call :err "absolute addresses are not available in a batch program"
      set "lkn=!tv!" & %LOOKUP%
      if not defined fs call :err "unknown identifier '!tv!'"
      set "vab=!fs!"
      %ADV%
    )
    if defined vab (
      for %%V in (!vnl!) do (
        call :newsym %%V V !rt!
        for %%A in (!vab!) do (
          set "YN!ns!=!YN%%A!"
          set "YL!ns!=!YL%%A!"
        )
      )
    ) else     for %%V in (!vnl!) do (
      call :newsym %%V V !rt!
      set "VL!sc!=!VL%sc%! !ns!"
    )
    if "!tk!!tv!"=="O=" (
      %ADV%
      for %%V in (!vnl!) do (
        set "pl=!lev!" & %PFX%
        set "tcname=!px!%%V"
        call :tcinit !rt!
      )
    )
    if not "!tk!!tv!"=="O;" call :err "';' expected"
    %ADV%
  )
  exit /b 0
)

rem ptype -> rt (type id)
:ptype
set /a dp+=1
(
  set "rt="
  if "!tk!!tv!"=="Kpacked" %ADV%
  if /i "!tk!!tv!"=="Iobject" (
    call :objtype
  ) else if "!tk!"=="I" (
    set "lkn=!tv!" & %LOOKUP%
    if defined fs (
      for %%S in (!fs!) do if "!YK%%S!"=="T" set "rt=!YT%%S!"
    )
    if not defined rt (
      for %%W in (integer longint cardinal int64 qword longword) do if /i "!tv!"=="%%W" set rt=1
      if /i "!tv!"=="integer" if defined DIRT set rt=12
      if /i "!tv!"=="byte" set rt=8
      if /i "!tv!"=="word" set rt=9
      if /i "!tv!"=="shortint" set rt=10
      if /i "!tv!"=="smallint" set rt=11
      if /i "!tv!"=="boolean" set rt=2
      if /i "!tv!"=="char" set rt=3
      if /i "!tv!"=="string" set rt=4
      for %%W in (real double single extended comp) do if /i "!tv!"=="%%W" set rt=5
      if /i "!tv!"=="text" set rt=6
    )
    if defined rt (
      %ADV%
      if "!rt!"=="4" if "!tk!!tv!"=="O[" (
        %ADV%
        call :expr
        %POP%
        %ADV%
        set /a nty+=1
        set "TT!nty!=STR"
        set "TC!nty!=S"
        set "TSZ!nty!=256"
        set "TSL!nty!=!xv!"
        set "rt=!nty!"
      )
    ) else call :subrange
  ) else if "!tk!!tv!"=="Karray" (
    %ADV%
    if "!tk!!tv!"=="Kof" (
      %ADV%
      call :ptype
      set /a nty+=1
      set "TT!nty!=ARR"
      set "TC!nty!=A"
      set "TLO!nty!=0"
      set "THI!nty!=-1"
      set "TDY!nty!=1"
      set "TEL!nty!=!rt!"
      set "rt=!nty!"
      set "rt%dp%=!rt!"
      set /a dp-=1
      set "rt=!rt%dp%!"
      exit /b 0
    )
    if not "!tk!!tv!"=="O[" call :err "'[' expected after array"
    set "ad%dp%="
    for /l %%_ in (1,1,4) do if not "!tk!!tv!"=="O]" for /l %%_ in (1,1,4) do if not "!tk!!tv!"=="O]" (
      %ADV%
      call :ixrange
      set "ad%dp%=!ad%dp%! !rlo!:!rhi!:!rix!"
    )
    %ADV%
    if not "!tk!!tv!"=="Kof" call :err "'of' expected"
    %ADV%
    call :ptype
    set "at%dp%=!rt!"
    set "ar%dp%="
    for %%D in (!ad%dp%!) do set "ar%dp%=%%D !ar%dp%!"
    for %%D in (!ar%dp%!) do for /f "tokens=1-3 delims=:" %%a in ("%%D") do (
      set /a nty+=1
      set "TT!nty!=ARR"
      set "TC!nty!=A"
      set "TLO!nty!=%%a"
      set "THI!nty!=%%b"
      set "TIX!nty!=%%c"
      set "TEL!nty!=!at%dp%!"
      set "at%dp%=!nty!"
    )
    set "rt=!at%dp%!"
  ) else if "!tk!!tv!"=="Krecord" (
    %ADV%
    set /a nty+=1
    set "rr%dp%=!nty!"
    set "TT!nty!=REC"
    set "TC!nty!=C"
    set "TFL!nty!="
    call :fieldlist !nty!
    if not "!tk!!tv!"=="Kend" call :err "'end' expected after record"
    %ADV%
    set "rt=!rr%dp%!"
  ) else if "!tk!!tv!"=="O(" (
    set /a nty+=1
    set "re%dp%=!nty!"
    set "TT!nty!=ENUM"
    set "TC!nty!=O"
    set "TO!nty!=E"
    set "ev%dp%=0"
    set "TEN!nty!=!nty!"
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" (
      %ADV%
      call :newsym !tv! E !re%dp%!
      set "YV!ns!=!ev%dp%!"
      set "YQ!ns!=c"
      set "EN!re%dp%!_!ev%dp%!=!tv!"
      >>"%KF%" echo(::@E!re%dp%!_!ev%dp%!:.!tv!
      set /a ev%dp%+=1
      %ADV%
    )
    %ADV%
    set /a "TLO!re%dp%!=0, THI!re%dp%!=ev%dp%-1"
    set "rt=!re%dp%!"
  ) else if "!tk!!tv!"=="O^" (
    %ADV%
    set /a nty+=1
    set "TT!nty!=PTR"
    set "TC!nty!=P"
    set "TO!nty!=I"
    set "TPN!nty!=!tv!"
    set "rt=!nty!"
    %ADV%
  ) else if "!tk!!tv!"=="Kset" (
    %ADV%
    %ADV%
    call :ptype
    set /a nty+=1
    set "TT!nty!=SET"
    set "TC!nty!=T"
    set "TEL!nty!=!rt!"
    set "rt=!nty!"
  ) else if "!tk!!tv!"=="Kfile" (
    %ADV%
    set "rt=8"
    set "fut_=1"
    if "!tk!!tv!"=="Kof" (
      %ADV%
      call :ptype
      set "fut_="
    )
    set /a nty+=1
    set "TT!nty!=FILE"
    set "TC!nty!=F"
    set "TFB!nty!=1"
    set "TEL!nty!=!rt!"
    if defined fut_ set "TUT!nty!=1"
    set "rt=!nty!"
  ) else call :subrange
  set "rt%dp%=!rt!"
  set /a dp-=1
  set "rt=!rt%dp%!"
  exit /b 0
)

rem ===========================================================================
rem Objects (Turbo Pascal 5.5): a record with a hidden $vmt field; methods are
rem routines Type__Method with an implicit var parameter self; virtual
rem methods are called through the table @VM<type>_<method> (data lines).
rem ===========================================================================
rem objtype: "object [(Parent)] fields and method headings end" -> rt
:objtype
set /a dp+=1
(
  %ADV%
  set /a nty+=1
  set "ot%dp%=!nty!"
  set "TT!nty!=REC"
  set "TC!nty!=C"
  set "TOB!nty!=1"
  set "TNM!nty!=!tdn!"
  set "TFL!nty!= $vmt"
  set "TF!nty!_$vmt=1"
  set "TML!nty!="
  if "!tk!!tv!"=="O(" (
    %ADV%
    set "lkn=!tv!" & %LOOKUP%
    if not defined fs call :err "unknown parent object '!tv!'"
    for %%S in (!fs!) do set "op%dp%=!YT%%S!"
    for %%T in (!ot%dp%!) do for %%P in (!op%dp%!) do (
      set "TPAR%%T=%%P"
      set "TFL%%T=!TFL%%P!"
      for %%F in (!TFL%%P!) do set "TF%%T_%%F=!TF%%P_%%F!"
      set "TML%%T=!TML%%P!"
      for %%M in (!TML%%P!) do (
        set "TM%%T_%%M=!TM%%P_%%M!"
        set "TMV%%T_%%M=!TMV%%P_%%M!"
      )
    )
    %ADV%
    %ADV%
  )
  for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kend" for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kend" (
    set "om%dp%=0"
    if "!tk!!tv!"=="Kprocedure" set "om%dp%=1"
    if "!tk!!tv!"=="Kfunction" set "om%dp%=1"
    if "!tk!!tv!"=="Kconstructor" set "om%dp%=1"
    if "!tk!!tv!"=="Kdestructor" set "om%dp%=1"
    if "!om%dp%!"=="1" (call :methdecl !ot%dp%!) else (
      set "on%dp%="
      for /l %%_ in (1,1,8) do if "!tk!"=="I" for /l %%_ in (1,1,8) do if "!tk!"=="I" (
        set "on%dp%=!on%dp%! !tv!"
        %ADV%
        if "!tk!!tv!"=="O," %ADV%
      )
      if not "!tk!!tv!"=="O:" call :err "':' expected in object field"
      %ADV%
      call :ptype
      for %%T in (!ot%dp%!) do for %%F in (!on%dp%!) do (
        set "TF%%T_%%F=!rt!"
        set "TFL%%T=!TFL%%T! %%F"
      )
      if "!tk!!tv!"=="O;" %ADV%
    )
  )
  %ADV%
  for %%T in (!ot%dp%!) do for %%M in (!TML%%T!) do if defined TMV%%T_%%M for %%S in (!TM%%T_%%M!) do >>"%KF%" echo(::@VM%%T_%%M:!YX%%S!
  set "rt=!ot%dp%!"
  set "ro%dp%=!rt!"
  set /a dp-=1
  set "rt=!ro%dp%!"
  exit /b 0
)

rem methdecl TYPE: a method heading inside an object declaration
:methdecl
set /a dp+=1
(
  set "mk%dp%=!tv!"
  %ADV%
  set "mn%dp%=!tv!"
  for %%T in (%1) do set "mg%dp%=!TNM%%T!__!tv!"
  set /a nproc+=1
  call :newsym !mg%dp%! F 0
  set "ms%dp%=!ns!"
  set "YX!ns!=P!nproc!"
  set "YA!ns!=0"
  set "YMO!ns!=%1"
  if /i "!mk%dp%!"=="constructor" set "YCON!ns!=1"
  set /a nsc+=1
  set "YPS!ns!=!nsc!"
  set "SCP!nsc!=!sc!"
  set "mo%dp%=!sc!"
  set "sc=!nsc!"
  set /a lev+=1
  call :newsym self P %1
  for %%M in (!ms%dp%!) do (
    set "YA%%M=1"
    set "YA%%M_1=!ns!"
  )
  %ADV%
  if "!tk!!tv!"=="O(" (
    %ADV%
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" (
      set "mm%dp%=V"
      if "!tk!!tv!"=="Kvar" (
        set "mm%dp%=P"
        %ADV%
      ) else if "!tk!!tv!"=="Kconst" %ADV%
      set "ml%dp%="
      for /l %%_ in (1,1,8) do if "!tk!"=="I" for /l %%_ in (1,1,8) do if "!tk!"=="I" (
        set "ml%dp%=!ml%dp%! !tv!"
        %ADV%
        if "!tk!!tv!"=="O," %ADV%
      )
      %ADV%
      call :ptype
      for %%V in (!ml%dp%!) do (
        call :newsym %%V !mm%dp%! !rt!
        for %%M in (!ms%dp%!) do (
          set /a YA%%M+=1
          set /a "mj%dp%=YA%%M"
          set "YA%%M_!mj%dp%!=!ns!"
        )
      )
      if "!tk!!tv!"=="O;" %ADV%
    )
    %ADV%
  )
  if /i "!mk%dp%!"=="function" (
    %ADV%
    call :ptype
    set "YR!ms%dp%!=!rt!"
    call :newsym result V !rt!
    set "YN!ns!=$r"
  )
  set "sc=!mo%dp%!"
  set /a lev-=1
  %ADV%
  for %%T in (%1) do for %%N in (!mn%dp%!) do (
    set "TM%%T_%%N=!ms%dp%!"
    set "TMV%%T_%%N="
    set "mx%dp%= !TML%%T! "
    if "!mx%dp%: %%N =!"=="!mx%dp%!" set "TML%%T=!TML%%T! %%N"
  )
  if /i "!tk!!tv!"=="Ivirtual" (
    %ADV%
    if "!tk!"=="N" %ADV%
    %ADV%
    for %%T in (%1) do for %%N in (!mn%dp%!) do set "TMV%%T_%%N=1"
  )
  set /a dp-=1
  exit /b 0
)

rem methenter SYM: inside a method body the fields and methods of self are
rem visible (with self do); a constructor sets the type of the object
:methenter
(
  set /a nws+=1
  set "WSN!nws!=!CP!self"
  set "WSD!nws!=1"
  set "WST!nws!=!YMO%1!"
  set "MOT=!YMO%1!"
  if defined YCON%1 echo(for !@P!!@P!# in (!@B!!CP!self!@B!^) do set "!@P!!@P!#_$vmt=!YMO%1!"
  exit /b 0
)

rem methcall: call method sym mcs on the object text mco (static name or !v!);
rem the current token is the method name
:methcall
(
  set "CSELF=!mco!"
  set "CVIRT="
  for %%S in (!mcs!) do for %%T in (!YMO%%S!) do for %%N in (!YN%%S!) do (
    set "mcn=%%N"
    set "mcn=!mcn:*__=!"
  )
  if defined mcv set "CVIRT=!mcn!"
  call :callsub !mcs!
  exit /b 0
)

rem subrange lo..hi -> rt
:subrange
set /a dp+=1
(
  call :expr
  %POP%
  if not "!xq!"=="c" call :err "constant expected in subrange"
  set "sl%dp%=!xv!"
  set "st%dp%=!xt!"
  if not "!tk!!tv!"=="O.." call :err "'..' expected"
  %ADV%
  call :expr
  %POP%
  set /a nty+=1
  set "TT!nty!=SUB"
  set "TC!nty!=O"
  for %%C in (!st%dp%!) do (
    set "TO!nty!=!TO%%C!"
    set "TEN!nty!=!TEN%%C!"
  )
  set /a "TLO!nty!=sl%dp%, THI!nty!=xv"
  set "rt=!nty!"
  set /a dp-=1
  exit /b 0
)

rem ixrange -> rlo rhi rix (array index range)
:ixrange
(
  set "rix="
  if "!tk!"=="I" (
    set "lkn=!tv!" & %LOOKUP%
    if defined fs for %%S in (!fs!) do if "!YK%%S!"=="T" set "rix=!YT%%S!"
    if /i "!tv!"=="char" set rix=3
    if /i "!tv!"=="boolean" set rix=2
    if /i "!tv!"=="byte" (
      set /a nty+=1
      set "TT!nty!=SUB"
      set "TC!nty!=O"
      set "TO!nty!=I"
      set "TLO!nty!=0"
      set "THI!nty!=255"
      set "rix=!nty!"
    )
  )
  if defined rix (
    %ADV%
    if "!rix!"=="3" (set rlo=0& set rhi=255) else if "!rix!"=="2" (set rlo=0& set rhi=1) else for %%C in (!rix!) do (
      set "rlo=!TLO%%C!"
      set "rhi=!THI%%C!"
    )
  ) else (
    call :subrange
    set "rix=!rt!"
    for %%C in (!rix!) do (
      set "rlo=!TLO%%C!"
      set "rhi=!THI%%C!"
    )
  )
  exit /b 0
)

rem fieldlist TYPE: record fields up to 'end' or ')'
:fieldlist
set /a dp+=1
(
  set "fr%dp%=%1"
  for /l %%_ in (1,1,16) do if "!tk!"=="I" for /l %%_ in (1,1,16) do if "!tk!"=="I" (
    set "fnl%dp%="
    for /l %%_ in (1,1,8) do if "!tk!"=="I" for /l %%_ in (1,1,8) do if "!tk!"=="I" (
      set "fnl%dp%=!fnl%dp%! !tv!"
      %ADV%
      if "!tk!!tv!"=="O," %ADV%
    )
    if not "!tk!!tv!"=="O:" call :err "':' expected in record field"
    %ADV%
    call :ptype
    for %%F in (!fnl%dp%!) do (
      set "TF!fr%dp%!_%%F=!rt!"
      set "TFL!fr%dp%!=!TFL%1! %%F"
    )
    if "!tk!!tv!"=="O;" %ADV%
  ) else if "!tk!!tv!"=="Kcase" (
    %ADV%
    set "ct%dp%=!tv!"
    %ADV%
    if "!tk!!tv!"=="O:" (
      %ADV%
      for %%F in (!ct%dp%!) do (
        set "TF!fr%dp%!_%%F=1"
        set "TFL!fr%dp%!=!TFL%1! %%F"
      )
      %ADV%
    )
    %ADV%
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="Kend" if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="Kend" if not "!tk!!tv!"=="O)" (
      for /l %%_ in (1,1,64) do if not "!tk!!tv!"=="O(" %ADV%
      %ADV%
      call :fieldlist !fr%dp%!
      %ADV%
      if "!tk!!tv!"=="O;" %ADV%
    )
  )
  set /a dp-=1
  exit /b 0
)

rem procedure / function declaration
:procdecl
set /a dp+=1
(
  set /a pdn+=1
  set "pq%dp%="
  for %%Q in (!pdn!) do set "pq%dp%=!PDK%%Q!"
  set "pk%dp%=!tv!"
  %ADV%
  set "pn%dp%=!tv!"
  set "pf%dp%="
  set /a tq=tp+1
  for %%Q in (!tq!) do if "!TK%%Q!!TV%%Q!"=="O." (
    %ADV%
    %ADV%
    set "pn%dp%=!pn%dp%!__!tv!"
  )
  if defined Y!sc!_!pn%dp%! for %%S in (!sc!) do for %%N in (!pn%dp%!) do set "pf%dp%=!Y%%S_%%N!"
  rem reuse the symbol only for the body of a forward or interface heading;
  rem a routine that already has a body (e.g. a private one of a unit) is shadowed
  if defined pf%dp% for %%S in (!pf%dp%!) do if defined YBD%%S set "pf%dp%="
  if defined pf%dp% for %%S in (!pf%dp%!) do if not "!YK%%S!"=="F" set "pf%dp%="
  if defined pf%dp% (
    for %%S in (!pf%dp%!) do set "ps%dp%=!YPS%%S!"
    %ADV%
    if "!tk!!tv!"=="O(" (
      for /l %%_ in (1,1,256) do if not "!tk!!tv!"=="O)" %ADV%
      %ADV%
    )
    if "!tk!!tv!"=="O:" (
      %ADV%
      %ADV%
    )
  ) else (
    set /a nproc+=1
    call :newsym !pn%dp%! F 0
    set "pf%dp%=!ns!"
    set "YX!ns!=P!nproc!"
    set "YA!ns!=0"
    set /a nsc+=1
    set "ps%dp%=!nsc!"
    set "SCP!nsc!=!sc!"
    set "YPS!ns!=!nsc!"
    %ADV%
    set "os%dp%=!sc!"
    set "sc=!ps%dp%!"
    set /a lev+=1
    if "!tk!!tv!"=="O(" (
      %ADV%
      for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" (
        if "!tk!!tv!"=="Kprocedure" (call :procparam !pf%dp%!) else if "!tk!!tv!"=="Kfunction" (call :procparam !pf%dp%!) else (
        set "pm%dp%=V"
        if "!tk!!tv!"=="Kvar" (
          set "pm%dp%=P"
          %ADV%
        ) else if "!tk!!tv!"=="Kconst" (
          %ADV%
        )
        set "pnl%dp%="
        for /l %%_ in (1,1,8) do if "!tk!"=="I" for /l %%_ in (1,1,8) do if "!tk!"=="I" (
          set "pnl%dp%=!pnl%dp%! !tv!"
          %ADV%
          if "!tk!!tv!"=="O," %ADV%
        )
        if "!tk!!tv!"=="O:" (
          %ADV%
          if "!tk!!tv!"=="Karray" (
            %ADV%
            set "pcl%dp%="
            if "!tk!!tv!"=="O[" (
              %ADV%
              set "pcl%dp%=!tv!"
              %ADV%
              %ADV%
              set "pch%dp%=!tv!"
              %ADV%
              %ADV%
              call :ptype
              %ADV%
            )
            %ADV%
            call :ptype
            set /a nty+=1
            set "TT!nty!=ARR"
            set "TC!nty!=A"
            set "TLO!nty!=0"
            set "THI!nty!=-1"
            set "TDY!nty!=1"
            set "TOP!nty!=1"
            set "TEL!nty!=!rt!"
            set "rt=!nty!"
            set "pm%dp%=P"
            if defined pcl%dp% (
              set "TCV!nty!=1"
              set "pct%dp%=!nty!"
              call :newsym !pcl%dp%! V 1
              set "TCL!nty!=!ns!"
              call :newsym !pch%dp%! V 1
              set "TCH!nty!=!ns!"
            )
          ) else call :ptype
        ) else set "rt=4"
        for %%V in (!pnl%dp%!) do (
          call :newsym %%V !pm%dp%! !rt!
          for %%F in (!pf%dp%!) do (
            set /a YA%%F+=1
            set /a "pi%dp%=YA%%F"
            set "YA%%F_!pi%dp%!=!ns!"
          )
        )
        )
        if "!tk!!tv!"=="O;" %ADV%
      )
      %ADV%
    )
    if "!pk%dp%!"=="function" (
      if not "!tk!!tv!"=="O:" call :err "':' expected after function parameters"
      %ADV%
      call :ptype
      set "YR!pf%dp%!=!rt!"
      call :newsym result V !rt!
      set "YN!ns!=$r"
    )
    set "sc=!os%dp%!"
    set /a lev-=1
  )
  if defined pq%dp% for %%K in (!pq%dp%!) do if defined GRP%%K for %%S in (!pf%dp%!) do (
    set "YG%%S=!GRP%%K!"
    set "YE%%S=!GE%%K!"
    set "GX%%K=!YX%%S!"
  )
  if not "!tk!!tv!"=="O;" call :err "';' expected after procedure heading"
  %ADV%
  if /i "!tk!!tv!"=="Iforward" (
    %ADV%
    %ADV%
  ) else (
    if !lev! GEQ 1 set "NEST!sc!=1"
    set "os%dp%=!sc!"
    set "oc%dp%=!CP!"
    set "ot%dp%=!tmpn!"
    set "pw%dp%=!LW!"
    set "LW="
    set "sc=!ps%dp%!"
    set /a lev+=1, tmpn=0
    set "CP=F!CFR!_"
    for %%F in (!pf%dp%!) do (
      set "YBD%%F=1"
      set "BLAB=!YX%%F!"
      set "BSYM=%%F"
    )
    set "FCUR!lev!=!pf%dp%!"
    call :block
    set "sc=!os%dp%!"
    set "CP=!oc%dp%!"
    set "tmpn=!ot%dp%!"
    set "LW=!pw%dp%!"
    set /a lev-=1
    if not "!tk!!tv!"=="O;" call :err "';' expected after procedure body"
    %ADV%
  )
  set /a dp-=1
  exit /b 0
)

rem procparam OWNER: a procedural/functional parameter "procedure f(...)" or
rem "function f(...): T". The parameter (kind Q) holds the label of the routine.
:procparam
set /a dp+=1
(
  set "qk%dp%=!tv!"
  %ADV%
  call :newsym !tv! Q 0
  set "qs%dp%=!ns!"
  for %%F in (%1) do (
    set /a YA%%F+=1
    set /a "qi%dp%=YA%%F"
    set "YA%%F_!qi%dp%!=!ns!"
  )
  set "YA!ns!=0"
  %ADV%
  set "qo%dp%=!sc!"
  set /a nsc+=1
  set "sc=!nsc!"
  set "SCP!nsc!=!qo%dp%!"
  if "!tk!!tv!"=="O(" (
    %ADV%
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" (
      set "qm%dp%=V"
      if "!tk!!tv!"=="Kvar" (
        set "qm%dp%=P"
        %ADV%
      ) else if "!tk!!tv!"=="Kconst" %ADV%
      set "qn%dp%="
      for /l %%_ in (1,1,8) do if "!tk!"=="I" for /l %%_ in (1,1,8) do if "!tk!"=="I" (
        set "qn%dp%=!qn%dp%! !tv!"
        %ADV%
        if "!tk!!tv!"=="O," %ADV%
      )
      %ADV%
      call :ptype
      for %%V in (!qn%dp%!) do (
        call :newsym %%V !qm%dp%! !rt!
        for %%Q in (!qs%dp%!) do (
          set /a YA%%Q+=1
          set /a "qj%dp%=YA%%Q"
          set "YA%%Q_!qj%dp%!=!ns!"
        )
      )
      if "!tk!!tv!"=="O;" %ADV%
    )
    %ADV%
  )
  if "!qk%dp%!"=="function" (
    %ADV%
    call :ptype
    set "YR!qs%dp%!=!rt!"
  )
  set "sc=!qo%dp%!"
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem Statements
rem ===========================================================================
:compound
(
  if not "!tk!!tv!"=="Kbegin" call :err "'begin' expected"
  %ADV%
  call :stmtlist
  if not "!tk!!tv!"=="Kend" call :err "'end' expected but '!tv!' found"
  %ADV%
  exit /b 0
)

rem stmtlist: statements separated by ';'. After a statement that may break
rem or continue, the rest of the list runs under a guard on the loop flag.
:stmtlist
set /a dp+=1
(
  set "go%dp%=0"
  set "sj%dp%=!JF!"
  set "JF=0"
  call :stmt
  for /l %%_ in (1,1,16) do if "!tk!!tv!"=="O;" for /l %%_ in (1,1,16) do if "!tk!!tv!"=="O;" for /l %%_ in (1,1,16) do if "!tk!!tv!"=="O;" (
    %ADV%
    if "!JF!"=="1" if defined LW (
      echo(if !@B!!LW!!@B!==1 (
      set /a go%dp%+=1
      set "sj%dp%=1"
      set "JF=0"
    )
    call :stmt
  )
  for /l %%_ in (1,1,!go%dp%!) do echo(!@R!
  if "!sj%dp%!"=="1" set "JF=1"
  set /a dp-=1
  exit /b 0
)

:stmt
set /a dp+=1
(
  set "sv%dp%=!tmpn!"
  if "!tk!"=="N" (
    if not "%dp%"=="!TOPDP!" call :err "labels are supported only on statements of the outermost begin-end"
    echo(rem.
    echo(!@R!
    echo(:L!LBP!_!tv!
    echo((
    %ADV%
    %ADV%
  )
  if "!tk!"=="K" (
    if "!tv!"=="begin" (call :compound) else if "!tv!"=="if" (call :s_if) else if "!tv!"=="while" (call :s_while) else if "!tv!"=="repeat" (call :s_repeat) else if "!tv!"=="for" (call :s_for) else if "!tv!"=="case" (call :s_case) else if "!tv!"=="with" (call :s_with) else if "!tv!"=="goto" (
      %ADV%
      call :s_goto
    ) else echo(rem.
  ) else if "!tk!"=="I" (call :s_ident) else echo(rem.
  set "tmpn=!sv%dp%!"
  set /a dp-=1
  exit /b 0
)

rem s_goto: goto to a label of this routine, or to one of an outer routine
rem (non-local: set @GT and return; call sites pass it up to the owner).
:s_goto
(
  set "go_="
  set "gs_=!sc!"
  for /l %%_ in (1,1,32) do if not defined go_ if not "!gs_!"=="0" (
    if defined LBL_!gs_!_!tv! (set "go_=!gs_!") else for %%S in (!gs_!) do set "gs_=!SCP%%S!"
  )
  if not defined go_ set "go_=!sc!"
  if "!go_!"=="!sc!" (echo(goto :L!LBP!_!tv!) else (
    for %%S in (!go_!) do (
      set "NLT_%%S=!NLT_%%S! !tv!"
      echo(set "@GT=!SLB%%S!_!tv!"
    )
    echo(exit /b 0
  )
  %ADV%
  exit /b 0
)

rem gtcheck: after a call, pass a pending non-local goto up or take it here
:gtcheck
(
  for %%L in (!NLT_%sc%!) do echo(if "!@B!@GT!@B!"=="!LBP!_%%L" (set "@GT=" !@A! goto :L!LBP!_%%L!@R!
  echo(if defined @GT exit /b 0
  exit /b 0
)

rem cond: parse a boolean expression -> ct (text usable as an if operand)
:cond
(
  call :expr
  %POP%
  %IFOP%
  set "ct=!io!"
  exit /b 0
)

:s_if
set /a dp+=1
(
  %ADV%
  call :cond
  if not "!tk!!tv!"=="Kthen" call :err "'then' expected"
  %ADV%
  echo(if !ct! NEQ 0 (
  call :stmt
  set "ij%dp%=!JF!"
  if "!tk!!tv!"=="Kelse" (
    %ADV%
    echo(!@R! else (
    call :stmt
  )
  echo(!@R!
  if "!ij%dp%!"=="1" set "JF=1"
  set /a dp-=1
  exit /b 0
)

rem hasjump: does the loop body starting at the current token contain
rem break or continue? -> hj=1. Conservative token scan.
:hasjump
(
  set "hj=0"
  set "hd=0"
  set "hq=!tp!"
  set "hs=0"
  for /l %%_ in (1,1,16) do if "!hs!"=="0" for /l %%_ in (1,1,16) do if "!hs!"=="0" for /l %%_ in (1,1,16) do if "!hs!"=="0" (
    for %%Q in (!hq!) do (
      set "hk=!TK%%Q!!TV%%Q!"
    )
    if /i "!hk!"=="Ibreak" set "hj=1"
    if /i "!hk!"=="Icontinue" set "hj=1"
    if "!hk!"=="Kbegin" set /a hd+=1
    if "!hk!"=="Kcase" set /a hd+=1
    if "!hk!"=="Krecord" set /a hd+=1
    if "!hk!"=="Krepeat" set /a hd+=1
    if "!hk!"=="Kend" set /a hd-=1
    if "!hk!"=="Kuntil" set /a hd-=1
    if "!hk!"=="E" set "hs=1"
    if !hd! LSS 0 set "hs=1"
    if !hd!==0 if "!hk!"=="O;" set "hs=1"
    if "%1"=="repeat" if !hd! LSS 0 set "hs=1"
    set /a hq+=1
  )
  exit /b 0
)

:s_while
set /a dp+=1
(
  %ADV%
  %TMP%
  set "ww%dp%=!tn!"
  set "wl%dp%=!LW!"
  echo(set "!tn!=1"
  echo(for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 (
  call :cond
  echo(if !ct!==0 (set "!ww%dp%!=0"!@R! else (
  echo(set "!ww%dp%!=1"
  set "LW=!ww%dp%!"
  if not "!tk!!tv!"=="Kdo" call :err "'do' expected"
  %ADV%
  call :stmt
  echo(!@R!
  echo(!@R!
  set "LW=!wl%dp%!"
  set "JF=0"
  set /a dp-=1
  exit /b 0
)

:expectdo
(
  if not "!tk!!tv!"=="Kdo" call :err "'do' expected"
  %ADV%
  exit /b 0
)

:s_repeat
set /a dp+=1
(
  %ADV%
  %TMP%
  set "ww%dp%=!tn!"
  set "wl%dp%=!LW!"
  echo(set "!tn!=1"
  echo(for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 for /l !@P!!@P!_ in (1,1,16^) do if !@B!!tn!!@B! NEQ 0 (
  echo(set "!tn!=1"
  set "LW=!ww%dp%!"
  call :stmtlist
  if not "!tk!!tv!"=="Kuntil" call :err "'until' expected"
  %ADV%
  echo(if !@B!!ww%dp%!!@B! NEQ 0 (
  call :cond
  echo(if !ct! NEQ 0 set "!ww%dp%!=0"
  echo(!@R!
  echo(!@R!
  set "LW=!wl%dp%!"
  set "JF=0"
  set /a dp-=1
  exit /b 0
)

:s_for
set /a dp+=1
(
  %ADV%
  set "fv%dp%=!tv!"
  call :desig
  if not "!dd!"=="0" call :err "simple variable expected as for-loop counter"
  set "fn%dp%=!dn!"
  if not "!tk!!tv!"=="O:=" call :err "':=' expected"
  %ADV%
  call :expr
  %POP%
  %IFOP%
  set "fa%dp%=!io!"
  set "fs%dp%=1"
  if "!tk!!tv!"=="Kdownto" (set "fs%dp%=-1") else if not "!tk!!tv!"=="Kto" call :err "'to' expected"
  %ADV%
  call :expr
  %POP%
  %IFOP%
  set "fb%dp%=!io!"
  if not "!tk!!tv!"=="Kdo" call :err "'do' expected"
  %ADV%
  call :hasjump
  set "wl%dp%=!LW!"
  if "!hj!"=="1" (
    %TMP%
    set "LW=!tn!"
    echo(set "!tn!=1"
    echo(for /l !@P!!@P!_ in (!fa%dp%!,!fs%dp%!,!fb%dp%!^) do if !@B!!tn!!@B! NEQ 0 (
    echo(set "!tn!=1"
  ) else (
    set "LW="
    echo(for /l !@P!!@P!_ in (!fa%dp%!,!fs%dp%!,!fb%dp%!^) do (
  )
  echo(set "!fn%dp%!=!@P!!@P!_"
  call :stmt
  echo(!@R!
  set "LW=!wl%dp%!"
  set "JF=0"
  set /a dp-=1
  exit /b 0
)

:s_case
set /a dp+=1
(
  %ADV%
  call :expr
  %POP%
  %TMP%
  set "cs%dp%=!tn!"
  echo(set /a "!tn!=!xv!"
  if not "!tk!!tv!"=="Kof" call :err "'of' expected"
  %ADV%
  %TMP%
  set "cm%dp%=!tn!"
  set "cn%dp%=0"
  set "cj%dp%=0"
  for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kend" if not "!tk!!tv!"=="Kelse" if not "!tk!!tv!"=="Iotherwise" for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kend" if not "!tk!!tv!"=="Kelse" if not "!tk!!tv!"=="Iotherwise" (
    echo(set "!cm%dp%!=0"
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O:" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O:" (
      call :expr
      %POP%
      %IFOP%
      set "cl%dp%=!io!"
      if "!tk!!tv!"=="O.." (
        %ADV%
        call :expr
        %POP%
        %IFOP%
        echo(if !@B!!cs%dp%!!@B! GEQ !cl%dp%! if !@B!!cs%dp%!!@B! LEQ !io! set "!cm%dp%!=1"
      ) else echo(if !@B!!cs%dp%!!@B! EQU !cl%dp%! set "!cm%dp%!=1"
      if "!tk!!tv!"=="O," %ADV%
    )
    %ADV%
    echo(if !@B!!cm%dp%!!@B!==1 (
    call :stmt
    if "!JF!"=="1" set "cj%dp%=1"
    echo(!@R! else (
    set /a cn%dp%+=1
    if "!tk!!tv!"=="O;" %ADV%
  )
  if "!tk!!tv!"=="Kelse" (
    set "tk=I"
    set "tv=otherwise"
  )
  if /i "!tk!!tv!"=="Iotherwise" (
    %ADV%
    call :stmtlist
    if "!JF!"=="1" set "cj%dp%=1"
  ) else echo(rem.
  for /l %%_ in (1,1,!cn%dp%!) do echo(!@R!
  if not "!tk!!tv!"=="Kend" call :err "'end' expected after case"
  %ADV%
  set "JF=!cj%dp%!"
  set /a dp-=1
  exit /b 0
)

:s_with
set /a dp+=1
(
  set "wn%dp%=!nws!"
  for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="Kdo" (
    %ADV%
    call :desig
    set /a nws+=1
    if "!dd!"=="1" (
      %TMP%
      echo(set "!tn!=!@B!!dn!!@B!"
      set "WSN!nws!=!tn!"
    ) else set "WSN!nws!=!dn!"
    set "WSD!nws!=!dd!"
    set "WST!nws!=!dt!"
  )
  %ADV%
  call :stmt
  set "nws=!wn%dp%!"
  set /a dp-=1
  exit /b 0
)

rem withfield NAME -> wf (with-stack index) when NAME is a field of a with record
:withfield
(
  set "wf="
  for /l %%W in (!nws!,-1,1) do if not defined wf (
    for %%T in (!WST%%W!) do if defined TF%%T_%~1 set "wf=%%W"
  )
  exit /b 0
)

rem statement starting with an identifier: assignment or procedure call
:s_ident
set /a dp+=1
(
  set "in%dp%=!tv!"
  set "wfn=!tv!" & %WITHF%
  set "fs="
  if not defined wf (set "lkn=!tv!" & %LOOKUP%)
  set "ik%dp%="
  if defined fs for %%S in (!fs!) do set "ik%dp%=!YK%%S!"
  set "if%dp%=!fs!"
  set "im%dp%=A"
  if not defined wf if not defined fs set "im%dp%=B"
  if "!im%dp%!"=="B" if defined MOT for %%T in (!MOT!) do if defined TM%%T_!tv! set "im%dp%=M"
  if "!im%dp%!"=="M" (
    set /a tq=tp+1
    for %%Q in (!tq!) do if "!TK%%Q!!TV%%Q!"=="O:=" set "im%dp%=R"
  )
  if "!im%dp%!"=="B" if /i "!tv!"=="inherited" set "im%dp%=H"
  if "!ik%dp%!"=="T" (
    set /a tq=tp+1
    for %%Q in (!tq!) do if "!TK%%Q!!TV%%Q!"=="O." for %%S in (!fs!) do if defined TOB!YT%%S! (
      set "im%dp%=Q"
      set "ik%dp%=q"
      set "iy%dp%=!YT%%S!"
    )
  )
  if "!ik%dp%!"=="Q" set "ik%dp%=F"
  if "!ik%dp%!"=="F" (
    set "iq%dp%=!tp!"
    set /a iq%dp%+=1
    for %%Q in (!iq%dp%!) do set "ia%dp%=!TK%%Q!!TV%%Q!"
    if not "!ia%dp%!"=="O:=" set "im%dp%=F"
  )
  if "!im%dp%!"=="M" (
    for %%T in (!MOT!) do for %%N in (!tv!) do (
      set "mcs=!TM%%T_%%N!"
      set "mcv=!TMV%%T_%%N!"
    )
    set "mco=!@B!!CP!self!@B!"
    set "im_=!mcs!"
    call :methcall
    for %%S in (!im_!) do if not "!YR%%S!"=="0" (%POP%)
  ) else if "!im%dp%!"=="R" (
    %ADV%
    %ADV%
    call :expr
    for %%L in (!lev!) do for %%F in (!FCUR%%L!) do set "dt=!YR%%F!"
    set "dn=!CP!$r"
    set "dd=0"
    set "dk=v"
    call :assign
  ) else if "!im%dp%!"=="Q" (
    %ADV%
    %ADV%
    for %%T in (!iy%dp%!) do for %%N in (!tv!) do set "mcs=!TM%%T_%%N!"
    set "mcv="
    set "mco=!@B!!CP!self!@B!"
    set "im_=!mcs!"
    call :methcall
    for %%S in (!im_!) do if not "!YR%%S!"=="0" (%POP%)
  ) else if "!im%dp%!"=="H" (
    %ADV%
    for %%T in (!MOT!) do for %%P in (!TPAR%%T!) do for %%N in (!tv!) do set "mcs=!TM%%P_%%N!"
    set "mcv="
    set "mco=!@B!!CP!self!@B!"
    set "im_=!mcs!"
    call :methcall
    for %%S in (!im_!) do if not "!YR%%S!"=="0" (%POP%)
  ) else   if "!im%dp%!"=="B" (call :bproc) else if "!im%dp%!"=="F" (
    call :callsub !if%dp%!
    for %%S in (!if%dp%!) do if not "!YR%%S!"=="0" (%POP%)
  ) else (
    call :desig
    if "!dk!"=="m" (
      set "im_=!mcs!"
      call :methcall
      for %%S in (!im_!) do if not "!YR%%S!"=="0" (%POP%)
    ) else (
    set "an%dp%=!dn!"
    set "ad%dp%=!dd!"
    set "at%dp%=!dt!"
    set "ak%dp%=!dk!"
    set "ab%dp%=!sbn!"
    set "ae%dp%=!sbd!"
    set "ai%dp%=!sbi!"
    if not "!tk!!tv!"=="O:=" call :err "':=' expected but '!tv!' found"
    %ADV%
    call :expr
    set "dn=!an%dp%!"
    set "dd=!ad%dp%!"
    set "dt=!at%dp%!"
    set "dk=!ak%dp%!"
    set "sbn=!ab%dp%!"
    set "sbd=!ae%dp%!"
    set "sbi=!ai%dp%!"
    call :assign
    )
  )
  if "!ik%dp%!"=="T" call :err "type name in statement position"
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem Expressions. Operand stack: XT type, XV text, XQ quality, XN plain name.
rem   quality c: constant (XV is a number, or the text of a string constant)
rem           s: XV is a plain variable (ordinal: its name; string: !name!)
rem           e: XV is an expression text (ordinal: set /a syntax)
rem           n/d: composite value by name (n: XV is the name; d: XV is a
rem                variable holding the name)
rem Operator stack: OO op, OL precedence. Shunting-yard, no recursion except
rem for function arguments and indexes.
rem ===========================================================================
:pop
(
  for %%X in (!xsp!) do (
    set "xt=!XT%%X!"
    set "xv=!XV%%X!"
    set "xq=!XQ%%X!"
    set "xn=!XN%%X!"
  )
  set /a xsp-=1
  exit /b 0
)

:push
(
  set /a xsp+=1
  for %%X in (!xsp!) do (
    set "XT%%X=!xt!"
    set "XV%%X=!xv!"
    set "XQ%%X=!xq!"
    set "XN%%X=!xn!"
  )
  exit /b 0
)

rem derefres: the function result on the stack is a pointer followed by ^;
rem read the designator f(x)^... that starts from it.
:derefres
(
  %POP%
  if "!xq!"=="c" (
    %TMP%
    echo(set "!tn!=!xv!"
    set "xn=!tn!"
  ) else if not "!xq!"=="s" call :mat
  set "DPREN=!xn!"
  set "DPRET=!xt!"
  call :desig
  if "!dk!"=="m" (call :methcall) else call :readdesig
  exit /b 0
)

rem mat: materialize an ordinal expression into a temporary.
:mat
(
  if not "!xq!"=="c" if not "!xq!"=="s" (
    %TMP%
    echo(set /a "!tn!=!xv!"
    set "xv=!tn!"
    set "xq=s"
    set "xn=!tn!"
  )
  exit /b 0
)

rem ifop: the popped operand as an operand of if -> io
:ifop
(
  for %%C in (!xt!) do set "xc=!TC%%C!"
  if "!xc!"=="S" (set "io=!xv!") else (
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    if "!xq!"=="c" (set "io=!xv!") else set "io=!@B!!xn!!@B!"
  )
  exit /b 0
)

rem chtext: popped char operand -> xv as string text, xt=4
:chtext
(
  if "!xq!"=="c" (
    if !xv! LSS 32 set "CTL!xv!=1"
    set "xv=!@B!@C!xv!:~1!@B!"
  ) else (
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    %TMP%
    set "CTLA=1"
    echo(set "!tn!="
    echo(for !@P!!@P!# in (!@B!!xn!!@B!^) do if defined @C!@P!!@P!# set "!tn!=!@B!@C!@P!!@P!#:~1!@B!"
    set "xv=!@B!!tn!!@B!"
    set "xn=!tn!"
    set "xq=s"
  )
  set "xt=4"
  exit /b 0
)

rem convert TYPE: adapt the popped operand to the class of TYPE
:convert
(
  for %%C in (%1) do set "cc=!TC%%C!"
  for %%C in (!xt!) do (
    set "xc=!TC%%C!"
    set "xo=!TO%%C!"
  )
  if "!cc!"=="S" if "!xc!"=="A" call :catostr
  if "!cc!"=="A" if not "!xc!"=="A" (
    call :isca %1
    if "!ica!"=="1" (
      %TMP%
      set "cfn=!tn!"
      set "cft=%1"
      call :strtoca
      set "xv=!cfn!"
      set "xq=n"
      set "xt=%1"
      set "xn="
    )
  )
  if "!cc!"=="S" if "!xc!"=="O" call :chtext
  if "!cc!"=="R" if "!xc!"=="O" call :toreal
  if "!cc!"=="O" if "!xc!"=="R" (
    echo(set "@ra=!xv!"
    echo(call :@rtrunc
    %TMP%
    echo(set "!tn!=!@B!@ri!@B!"
    set "xv=!tn!"
    set "xq=s"
    set "xn=!tn!"
    set "xt=1"
  )
  exit /b 0
)

rem isca TYPE: is TYPE an array of char (ISO string)? -> ica=1
:isca
(
  set "ica=0"
  if "!TC%1!"=="A" for %%E in (!TEL%1!) do if "!TO%%E!"=="C" if not "!TC%%E!"=="A" set "ica=1"
  exit /b 0
)

rem catostr: the popped char-array operand -> string temporary
:catostr
(
  for %%C in (!xt!) do set /a "can=THI%%C-TLO%%C"
  if "!xq!"=="d" (set "can_=!@B!!xv!!@B!") else set "can_=!xv!"
  %TMP%
  echo(set "!tn!="
  echo(for !@P!!@P!z in (!can_!^) do for /l !@P!!@P!y in (0,1,!can!^) do for !@P!!@P!x in (!@B!!@P!!@P!z_!@P!!@P!y!@B!^) do if defined @C!@P!!@P!x set "!tn!=!@B!!tn!!@B!!@B!@C!@P!!@P!x:~1!@B!"
  set "xv=!@B!!tn!!@B!"
  set "xt=4"
  set "xq=s"
  set "xn=!tn!"
  exit /b 0
)

rem strtoca: fill the char array named cfn (text; dynamic names as !v!) of
rem type cft from the popped string/char operand, padding with spaces
:strtoca
(
  for %%C in (!xt!) do if "!TC%%C!"=="O" call :chtext
  set /a "can=THI%cft%-TLO%cft%"
  set "cap="
  for /l %%_ in (0,1,!can!) do set "cap=!cap! "
  echo(set "@sq=!xv!!cap!"
  echo(for !@P!!@P!z in (!cfn!^) do for /l !@P!!@P!y in (0,1,!can!^) do (
  echo(set "@ch=!@B!@sq:~!@P!!@P!y,1!@B!"
  call :copylib ORD
  echo(set /a "!@P!!@P!z_!@P!!@P!y=@rd"
  echo(!@R!
  exit /b 0
)

rem toreal: popped ordinal operand -> real (xv is "M:E" or !temp!)
:toreal
(
  set "USE_REAL=1"
  for %%C in (!xt!) do set "xc=!TC%%C!"
  if not "!xc!"=="R" (
    if "!xq!"=="c" (
      set /a "rm=!xv!, re=0"
      call :rnorm
      set "xv=!rv!"
    ) else (
      echo(set /a "@ri=!xv!"
      echo(call :@ri2r
      %TMP%
      echo(set "!tn!=!@B!@rr!@B!"
      set "xv=!@B!!tn!!@B!"
      set "xq=s"
      set "xn=!tn!"
    )
    set "xt=5"
  )
  exit /b 0
)

rem rnorm: compile-time normalization of rm * 10^re -> rv ("M:E", 8 digits)
:rnorm
(
  set "rs="
  if !rm! LSS 0 (
    set "rs=-"
    set /a "rm=-rm"
  )
  if "!rm!"=="0" (set "rv=0:0") else (
    for /l %%_ in (1,1,4) do if !rm! GEQ 100000000 (
      set /a "rd=rm%%10, rm/=10, re+=1"
      if !rd! GEQ 5 set /a "rm+=1"
    )
    for /l %%_ in (1,1,9) do if !rm! LSS 10000000 set /a "rm*=10, re-=1"
    set "rv=!rs!!rm!:!re!"
  )
  exit /b 0
)

rem rlit: compile-time parse of the real literal in rl -> rv
:rlit
(
  set "ru="
  set "rx="
  for /f "tokens=1,2 delims=eE" %%a in ("!rl!") do (
    set "ru=%%a"
    set "rx=%%b"
  )
  if not defined rx set "rx=0"
  set "ri="
  set "rf="
  for /f "tokens=1,2 delims=." %%a in ("0!ru!.") do (
    set "ri=%%a"
    set "rf=%%b"
  )
  set "rt_=#!rf!"
  set "rn=0"
  for %%P in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!rt_:~%%P,1!"=="" (
    set /a "rn+=%%P"
    set "rt_=!rt_:~%%P!"
  )
  set "rd_=!ri!!rf!"
  for /f "tokens=* delims=0" %%a in ("!rd_!") do set "rd_=%%a"
  if "!rd_:~0,1!"=="0" set "rd_="
  if not defined rd_ (set "rv=0:0") else (
    set /a "re=rx-rn"
    set "rt_=#!rd_!"
    set "rk=0"
    for %%P in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!rt_:~%%P,1!"=="" (
      set /a "rk+=%%P"
      set "rt_=!rt_:~%%P!"
    )
    if !rk! GTR 9 (
      set /a "re+=rk-9"
      set "rd_=!rd_:~0,9!"
    )
    set /a "rm=rd_"
    call :rnorm
  )
  exit /b 0
)

rem realop OP: real arithmetic on a* and b* (both converted) -> x*
:realop
(
  set "xt=!bt!"
  set "xv=!bv!"
  set "xq=!bq!"
  set "xn=!bn!"
  call :toreal
  set "rb_=!xv!"
  set "xt=!at!"
  set "xv=!av!"
  set "xq=!aq!"
  set "xn=!an!"
  call :toreal
  echo(set "@ra=!xv!"
  echo(set "@rb=!rb_!"
  if "!op!"=="add" echo(call :@radd
  if "!op!"=="sub" echo(call :@rsub
  if "!op!"=="mul" echo(call :@rmul
  if "!op!"=="rdiv" echo(call :@rdiv
  %TMP%
  echo(set "!tn!=!@B!@rr!@B!"
  set "xv=!@B!!tn!!@B!"
  set "xt=5"
  set "xq=s"
  set "xn=!tn!"
  exit /b 0
)

:expr
set /a dp+=1
(
  set "eb%dp%=!osp!"
  set "em%dp%=0"
  set "ed%dp%=0"
  for /l %%_ in (1,1,4) do if !ed%dp%!==0 for /l %%_ in (1,1,4) do if !ed%dp%!==0 for /l %%_ in (1,1,4) do if !ed%dp%!==0 for /l %%_ in (1,1,4) do if !ed%dp%!==0 for /l %%_ in (1,1,4) do if !ed%dp%!==0 (
    if !em%dp%!==0 (
      if "!tk!!tv!"=="O(" (
        set /a osp+=1
        set "OO!osp!=("
        set "OL!osp!=0"
        %ADV%
      ) else if "!tk!!tv!"=="Knot" (
        set /a osp+=1
        set "OO!osp!=not"
        set "OL!osp!=4"
        %ADV%
      ) else if "!tk!!tv!"=="O-" (
        set /a osp+=1
        set "OO!osp!=neg"
        set "OL!osp!=4"
        %ADV%
      ) else if "!tk!!tv!"=="O+" (
        %ADV%
      ) else (
        set "fq=0"
        if "!tk!"=="N" (
          set /a "xv=!tv!"
          set "xt=1"
          set "xq=c"
          set "xn="
          %PUSH%
          %ADV%
          set "fq=1"
        ) else if "!tk!"=="I" if "!nws!"=="0" (
          set "lkn=!tv!"
          %LOOKUP%
          if defined fs (
            for %%S in (!fs!) do (
              set "fk=!YK%%S!"
              set "ft=!YT%%S!"
              set "pl=!YL%%S!"
              set "fy=!YV%%S!"
            )
            set /a tq=tp+1
            for %%Q in (!tq!) do set "nx=!TK%%Q!!TV%%Q!"
            if not "!nx!"=="O[" (
              if "!fk!"=="C" set "fq=2"
              if "!fk!"=="E" set "fq=2"
            )
            if "!fk!"=="V" (
              for %%C in (!ft!) do set "fc=!TC%%C!"
              if not "!nx!"=="O[" if not "!nx!"=="O." if not "!nx!"=="O^" (
                if "!fc!"=="O" set "fq=3"
                if "!fc!"=="S" set "fq=3"
                if "!fc!"=="R" set "fq=3"
              )
            )
          )
          if "!fq!"=="2" (
            set "xv=!fy!"
            set "xt=!ft!"
            set "xq=c"
            set "xn="
            %PUSH%
            %ADV%
          )
          if "!fq!"=="3" (
            %PFX%
            for %%S in (!fs!) do set "xn=!px!!YN%%S!"
            set "xv=!xn!"
            if not "!fc!"=="O" set "xv=!@B!!xn!!@B!"
            set "xt=!ft!"
            set "xq=s"
            %PUSH%
            %ADV%
          )
        )
        if "!fq!"=="0" call :operand
        set "em%dp%=1"
      )
    ) else (
      set "bo="
      set "bp=0"
      if "!tk!"=="O" if "!tv!"=="=" (set "bo=eq") else if "!tv!"=="<=" (set "bo=le") else if "!tv!"==">=" (set "bo=ge") else for /f "delims=" %%Z in ("!tv!") do set "bo=!BO_%%Z!"
      if "!tk!"=="K" for %%Z in (!tv!) do set "bo=!BO_%%Z!"
      if defined bo for %%Z in (!bo!) do set "bp=!PR_%%Z!"
      set "rf=0"
      if !osp! GTR !eb%dp%! for %%O in (!osp!) do if not "!OO%%O!"=="(" (
        if defined bo (if !OL%%O! GEQ !bp! set "rf=1") else set "rf=1"
      )
      if !rf!==1 (call :reduce) else if defined bo (
        set /a osp+=1
        set "OO!osp!=!bo!"
        set "OL!osp!=!bp!"
        %ADV%
        set "em%dp%=0"
      ) else if "!tk!!tv!"=="O)" (
        if !osp! GTR !eb%dp%! (
          set /a osp-=1
          %ADV%
        ) else set "ed%dp%=1"
      ) else set "ed%dp%=1"
    )
  )
  set /a dp-=1
  exit /b 0
)

rem reduce: apply the operator on top of the operator stack
:reduce
(
  for %%O in (!osp!) do set "op=!OO%%O!"
  set /a osp-=1
  %POP%
  set "bt=!xt!"
  set "bv=!xv!"
  set "bq=!xq!"
  set "bn=!xn!"
  for %%C in (!bt!) do (
    set "bc=!TC%%C!"
    set "bf=!TO%%C!"
  )
  if "!bq!"=="c" if "!bc!"=="O" if "!bv:~0,1!"=="-" set "bv=(!bv!)"
  if "!op!"=="not" (
    if "!bf!"=="B" (
      if "!bq!"=="c" (set /a "xv=1-!bv!") else set "xv=(1-!bv!)"
    ) else (
      if "!bq!"=="c" (set /a "xv=~!bv!") else set "xv=(~!bv!)"
    )
    set "xq=e"
    if "!bq!"=="c" set "xq=c"
    set "xn="
    %PUSH%
  ) else if "!op!"=="neg" (
    if "!bc!"=="R" (
      set "xt=5"
      if "!bq!"=="c" (
        if "!bv:~0,1!"=="-" (set "xv=!bv:~1!") else if not "!bv!"=="0:0" (set "xv=-!bv!") else set "xv=!bv!"
        set "xq=c"
        set "xn="
      ) else (
        %TMP%
        echo(set "!tn!=!bv!"
        echo(if "!@B!!tn!:~0,1!@B!"=="-" (set "!tn!=!@B!!tn!:~1!@B!"!@R! else if not "!@B!!tn!!@B!"=="0:0" set "!tn!=-!@B!!tn!!@B!"
        set "xv=!@B!!tn!!@B!"
        set "xq=s"
        set "xn=!tn!"
      )
    ) else (
      if "!bq!"=="c" (set /a "xv=-!bv!") else set "xv=(-!bv!)"
      set "xq=e"
      if "!bq!"=="c" set "xq=c"
      set "xn="
    )
    %PUSH%
  ) else (
    %POP%
    set "at=!xt!"
    set "av=!xv!"
    set "aq=!xq!"
    set "an=!xn!"
    for %%C in (!at!) do (
      set "ac=!TC%%C!"
      set "af=!TO%%C!"
    )
    if "!aq!"=="c" if "!ac!"=="O" if "!av:~0,1!"=="-" set "av=(!av!)"
    if "!bc!"=="A" if not "!op!"=="in" (
      call :isca !bt!
      if "!ica!"=="1" (
        set "xt=!bt!" & set "xv=!bv!" & set "xq=!bq!" & set "xn=!bn!"
        call :catostr
        set "bt=!xt!" & set "bv=!xv!" & set "bq=!xq!" & set "bn=!xn!" & set "bc=S" & set "bf="
      )
    )
    if "!ac!"=="A" (
      call :isca !at!
      if "!ica!"=="1" (
        set "xt=!at!" & set "xv=!av!" & set "xq=!aq!" & set "xn=!an!"
        call :catostr
        set "at=!xt!" & set "av=!xv!" & set "aq=!xq!" & set "an=!xn!" & set "ac=S" & set "af="
      )
    )
    set "ok=0"
    if "!ac!"=="T" set "ok=2"
    if "!bc!"=="T" if not "!op!"=="in" set "ok=2"
    if "!ok!"=="2" for %%Z in (add sub mul eq ne le ge) do if "!op!"=="%%Z" (
      call :setop
      set "ok=1"
    )
    if "!ok!"=="0" if "!op!"=="add" (
      set "sx=0"
      if "!ac!"=="S" set "sx=1"
      if "!bc!"=="S" set "sx=1"
      if "!af!!bf!"=="CC" set "sx=1"
      set "rx=0"
      if "!ac!"=="R" set "rx=1"
      if "!bc!"=="R" set "rx=1"
      if "!sx!"=="1" (call :strcat) else if "!rx!"=="1" (call :realop) else (call :arith)
      set "ok=1"
    )
    set "rx=0"
    if "!ac!"=="R" set "rx=1"
    if "!bc!"=="R" set "rx=1"
    if "!op!"=="rdiv" set "rx=1"
    for %%Z in (sub mul rdiv) do if "!op!"=="%%Z" if "!rx!"=="1" (
      call :realop
      set "ok=1"
    )
    if "!ok!"=="0" for %%Z in (sub mul div mod and or xor shl shr) do if "!op!"=="%%Z" (
      call :arith
      set "ok=1"
    )
    if "!ok!"=="0" for %%Z in (eq ne lt le gt ge) do if "!op!"=="%%Z" (
      call :compare
      set "ok=1"
    )
    if "!op!"=="in" (
      call :inset
      set "ok=1"
    )
    %PUSH%
  )
  exit /b 0
)

rem arith: integer/boolean arithmetic on a* and b* -> x*
:arith
(
  set "xt=1"
  if "!af!!bf!"=="BB" set "xt=2"
  set "xn="
  if "!aq!!bq!"=="cc" (
    set "xq=c"
    if "!op!"=="add" set /a "xv=!av!+!bv!"
    if "!op!"=="sub" set /a "xv=!av!-!bv!"
    if "!op!"=="mul" set /a "xv=!av!*!bv!"
    if "!op!"=="div" set /a "xv=!av!/!bv!"
    if "!op!"=="mod" set /a "xv=!av!%%!bv!"
    if "!op!"=="and" set /a "xv=!av!&!bv!"
    if "!op!"=="or" set /a "xv=!av!|!bv!"
    if "!op!"=="xor" set /a "xv=(!av!|!bv!)-(!av!&!bv!)"
    if "!op!"=="shl" set /a "xv=!av!<<!bv!"
    if "!op!"=="shr" set /a "xv=!av!>>!bv!"
  ) else (
    set "xq=e"
    if "!op!"=="add" set "xv=(!av!+!bv!)"
    if "!op!"=="sub" set "xv=(!av!-!bv!)"
    if "!op!"=="mul" set "xv=(!av!*!bv!)"
    if "!op!"=="div" set "xv=(!av!/!bv!)"
    if "!op!"=="mod" set "xv=(!av!!@P!!@P!!bv!)"
    if "!op!"=="and" set "xv=(!av!!@A!!bv!)"
    if "!op!"=="or" set "xv=(!av!!@V!!bv!)"
    if "!op!"=="xor" set "xv=((!av!!@V!!bv!)-(!av!!@A!!bv!))"
    if "!op!"=="shl" set "xv=(!av!!@L!!@L!!bv!)"
    if "!op!"=="shr" set "xv=(!av!!@G!!@G!!bv!)"
  )
  exit /b 0
)

rem strcat: string concatenation a + b -> x*
:strcat
(
  set "xt=!bt!"
  set "xv=!bv!"
  set "xq=!bq!"
  set "xn=!bn!"
  if "!bc!"=="O" call :chtext
  set "sb=!xv!"
  set "sq=!xq!"
  set "xt=!at!"
  set "xv=!av!"
  set "xq=!aq!"
  set "xn=!an!"
  if "!ac!"=="O" call :chtext
  set "xv=!xv!!sb!"
  set "xt=4"
  set "xn="
  set "xq=e"
  exit /b 0
)

rem compare: relational operators -> boolean temporary
:compare
(
  set "rx=0"
  if "!ac!"=="R" set "rx=1"
  if "!bc!"=="R" set "rx=1"
  if "!rx!"=="1" (
    set "xt=!bt!"
    set "xv=!bv!"
    set "xq=!bq!"
    set "xn=!bn!"
    call :toreal
    set "rb_=!xv!"
    set "xt=!at!"
    set "xv=!av!"
    set "xq=!aq!"
    set "xn=!an!"
    call :toreal
    echo(set "@ra=!xv!"
    echo(set "@rb=!rb_!"
    echo(call :@rcmp
    %TMP%
    echo(set "!tn!=0"
    if "!op!"=="eq" echo(if !@B!@sc!@B! EQU 0 set "!tn!=1"
    if "!op!"=="ne" echo(if !@B!@sc!@B! NEQ 0 set "!tn!=1"
    if "!op!"=="lt" echo(if !@B!@sc!@B! LSS 0 set "!tn!=1"
    if "!op!"=="le" echo(if !@B!@sc!@B! LEQ 0 set "!tn!=1"
    if "!op!"=="gt" echo(if !@B!@sc!@B! GTR 0 set "!tn!=1"
    if "!op!"=="ge" echo(if !@B!@sc!@B! GEQ 0 set "!tn!=1"
    set "xt=2"
    set "xv=!tn!"
    set "xq=s"
    set "xn=!tn!"
    exit /b 0
  )
  set "sx=0"
  if "!ac!"=="S" set "sx=1"
  if "!bc!"=="S" set "sx=1"
  if "!sx!"=="0" if "!aq!!bq!"=="cc" (
    set "xv=0"
    if "!op!"=="eq" if !av! EQU !bv! set "xv=1"
    if "!op!"=="ne" if !av! NEQ !bv! set "xv=1"
    if "!op!"=="lt" if !av! LSS !bv! set "xv=1"
    if "!op!"=="le" if !av! LEQ !bv! set "xv=1"
    if "!op!"=="gt" if !av! GTR !bv! set "xv=1"
    if "!op!"=="ge" if !av! GEQ !bv! set "xv=1"
    set "xt=2"
    set "xq=c"
    set "xn="
    exit /b 0
  )
  if "!sx!"=="1" (
    set "xt=!bt!"
    set "xv=!bv!"
    set "xq=!bq!"
    set "xn=!bn!"
    if "!bc!"=="O" call :chtext
    set "sb=!xv!"
    set "xt=!at!"
    set "xv=!av!"
    set "xq=!aq!"
    set "xn=!an!"
    if "!ac!"=="O" call :chtext
    set "sa=!xv!"
    %TMP%
    echo(set "!tn!=0"
    if "!op!"=="eq" echo(if "!sa!"=="!sb!" set "!tn!=1"
    if "!op!"=="ne" echo(if not "!sa!"=="!sb!" set "!tn!=1"
    for %%Z in (lt le gt ge) do if "!op!"=="%%Z" (
      set "USE_SCMP=1"
      echo(set "@sa=!sa!"
      echo(set "@sb=!sb!"
      echo(call :@scmp
    )
    if "!op!"=="lt" echo(if !@B!@sc!@B! LSS 0 set "!tn!=1"
    if "!op!"=="le" echo(if !@B!@sc!@B! LEQ 0 set "!tn!=1"
    if "!op!"=="gt" echo(if !@B!@sc!@B! GTR 0 set "!tn!=1"
    if "!op!"=="ge" echo(if !@B!@sc!@B! GEQ 0 set "!tn!=1"
  ) else (
    set "xt=!bt!"
    set "xv=!bv!"
    set "xq=!bq!"
    set "xn=!bn!"
    %IFOP%
    set "ib=!io!"
    set "xt=!at!"
    set "xv=!av!"
    set "xq=!aq!"
    set "xn=!an!"
    %IFOP%
    %TMP%
    echo(set "!tn!=0"
    if "!op!"=="eq" echo(if !io! EQU !ib! set "!tn!=1"
    if "!op!"=="ne" echo(if !io! NEQ !ib! set "!tn!=1"
    if "!op!"=="lt" echo(if !io! LSS !ib! set "!tn!=1"
    if "!op!"=="le" echo(if !io! LEQ !ib! set "!tn!=1"
    if "!op!"=="gt" echo(if !io! GTR !ib! set "!tn!=1"
    if "!op!"=="ge" echo(if !io! GEQ !ib! set "!tn!=1"
  )
  set "xt=2"
  set "xv=!tn!"
  set "xq=s"
  set "xn=!tn!"
  exit /b 0
)

rem cindex: index a string constant (popped) with [expr] -> char operand
:cindex
(
  %POP%
  %TMP%
  set "ci_=!tn!"
  echo(set "!tn!=.!xv!"
  %ADV%
  call :expr
  %POP%
  %IFOP%
  %ADV%
  %TMP%
  set "ri=!tn!"
  echo(set /a "!tn!=!io!"
  echo(for !@P!!@P!# in (!@B!!ri!!@B!^) do set "@ch=!@B!!ci_!:~!@P!!@P!#,1!@B!"
  call :copylib ORD
  %TMP%
  echo(set "!tn!=!@B!@rd!@B!"
  set "xv=!tn!"
  set "xt=3"
  set "xq=s"
  set "xn=!tn!"
  %PUSH%
  exit /b 0
)

rem setval: make sure the popped set operand lives in a variable (xn)
:setval
(
  if "!xt!"=="99" (
    %TMP%
    set "sv_=!tn!"
    echo(set "!tn!= "
    for /l %%I in (1,1,!SLN%xv%!) do (
      set "sa=!SLA%xv%_%%I!"
      set "sb=!SLB%xv%_%%I!"
      echo(for /l !@P!!@P!# in (!sa!,1,!sb!^) do if "!@B!!sv_!: !@P!!@P!# =!@B!"=="!@B!!sv_!!@B!" set "!sv_!=!@B!!sv_!!@B!!@P!!@P!# "
    )
    set "xn=!sv_!"
    set "xv=!@B!!sv_!!@B!"
    set "xq=s"
    set "xt=7"
  )
  exit /b 0
)

rem setop: set operators on a* and b* -> x*
:setop
(
  set "xt=!bt!"
  set "xv=!bv!"
  set "xq=!bq!"
  set "xn=!bn!"
  call :setval
  set "sB=!xn!"
  set "xt=!at!"
  set "xv=!av!"
  set "xq=!aq!"
  set "xn=!an!"
  call :setval
  set "sA=!xn!"
  %TMP%
  if "!op!"=="add" (
    echo(set "!tn!=!@B!!sA!!@B!"
    echo(for !@P!!@P!# in (!@B!!sB!!@B!^) do if "!@B!!tn!: !@P!!@P!# =!@B!"=="!@B!!tn!!@B!" set "!tn!=!@B!!tn!!@B!!@P!!@P!# "
    set "xt=7"
  ) else if "!op!"=="sub" (
    echo(set "!tn!=!@B!!sA!!@B!"
    echo(for !@P!!@P!# in (!@B!!sB!!@B!^) do set "!tn!=!@B!!tn!: !@P!!@P!# = !@B!"
    set "xt=7"
  ) else if "!op!"=="mul" (
    echo(set "!tn!= "
    echo(for !@P!!@P!# in (!@B!!sA!!@B!^) do if not "!@B!!sB!: !@P!!@P!# =!@B!"=="!@B!!sB!!@B!" set "!tn!=!@B!!tn!!@B!!@P!!@P!# "
    set "xt=7"
  ) else (
    echo(set "!tn!=1"
    if not "!op!"=="ge" echo(for !@P!!@P!# in (!@B!!sA!!@B!^) do if "!@B!!sB!: !@P!!@P!# =!@B!"=="!@B!!sB!!@B!" set "!tn!=0"
    if not "!op!"=="le" echo(for !@P!!@P!# in (!@B!!sB!!@B!^) do if "!@B!!sA!: !@P!!@P!# =!@B!"=="!@B!!sA!!@B!" set "!tn!=0"
    if "!op!"=="ne" echo(set /a "!tn!=1-!tn!"
    set "xt=2"
  )
  if "!xt!"=="7" (set "xv=!@B!!tn!!@B!") else set "xv=!tn!"
  set "xq=s"
  set "xn=!tn!"
  exit /b 0
)

rem inset: a in [set constructor] -> boolean temporary
:inset
(
  set "xt=!at!"
  set "xv=!av!"
  set "xq=!aq!"
  set "xn=!an!"
  %IFOP%
  %TMP%
  echo(set "!tn!=0"
  if "!bt!"=="99" (
    for /l %%I in (1,1,!SLN%bv%!) do (
      set "sa=!SLA%bv%_%%I!"
      set "sb=!SLB%bv%_%%I!"
      if "!sa!"=="!sb!" (echo(if !io! EQU !sa! set "!tn!=1") else echo(if !io! GEQ !sa! if !io! LEQ !sb! set "!tn!=1"
    )
  ) else (
    echo(for !@P!!@P!# in (!io!^) do if not "!@B!!bn!: !@P!!@P!# =!@B!"=="!@B!!bn!!@B!" set "!tn!=1"
  )
  set "xt=2"
  set "xv=!tn!"
  set "xq=s"
  set "xn=!tn!"
  exit /b 0
)

rem ===========================================================================
rem Operands
rem ===========================================================================
:operand
(
  if "!tk!"=="N" (
    set /a "xv=!tv!"
    set "xt=1"
    set "xq=c"
    set "xn="
    %PUSH%
    %ADV%
  ) else if "!tk!"=="S" (call :strlit) else if "!tk!"=="C" (call :strlit) else if "!tk!"=="I" (call :identop) else if "!tk!!tv!"=="Knil" (
    set "xv=0"
    set "xt=1"
    set "xq=c"
    set "xn="
    %PUSH%
    %ADV%
  ) else if "!tk!!tv!"=="O@" (call :err "the address operator @ is not available in a batch program") else if "!tk!!tv!"=="O[" (call :setlit) else if "!tk!"=="R" (
    set "rl=!tv!"
    call :rlit
    set "xv=!rv!"
    set "xt=5"
    set "xq=c"
    set "xn="
    %PUSH%
    %ADV%
  ) else call :err "unexpected '!tv!' in expression"
  exit /b 0
)

rem strlit: a run of 'string' and #code tokens
:strlit
(
  set "sl="
  set "sx="
  set "sn=0"
  set "slf=0"
  set "sone="
  for /l %%_ in (1,1,8) do if defined SLK_!tk! for /l %%_ in (1,1,8) do if defined SLK_!tk! if "!tk!"=="S" (
    set "sl=!sl!!tv!"
    set /a sn+=1
    set "sone=S"
    %ADV%
  ) else if "!tk!"=="C" (
    set /a sn+=1
    set "sone=C!tv!"
    if !tv! GEQ 32 if !tv! LEQ 126 for %%# in (!tv!) do set "sl=!sl!!@C%%#:~1!"
    if "!tv!"=="9" set "sl=!sl!!@C9:~1!"
    set "sct=0"
    if !tv! GEQ 1 if !tv! LEQ 31 if not "!tv!"=="9" if not "!tv!"=="10" set "sct=1"
    if "!sct!"=="1" (
      set "CTL!tv!=1"
      if defined sl (
        set /a nk+=1
        >>"%KF%" echo(::@K!nk!:.!sl!
        set "sx=!sx!!@B!@K!nk!:~1!@B!"
      )
      set "sx=!sx!!@B!@C!tv!:~1!@B!"
      set "sl="
      set "slf=1"
    )
    if "!tv!"=="10" (
      if defined sl (
        set /a nk+=1
        >>"%KF%" echo(::@K!nk!:.!sl!
        set "sx=!sx!!@B!@K!nk!:~1!@B!"
      )
      set "sx=!sx!!@B!@LF!@B!"
      set "sl="
      set "slf=1"
    )
    %ADV%
  )
  if "!sn!"=="1" if "!sone!"=="S" if "!slf!"=="0" if not "!sl!"=="" if "!sl:~1!"=="" (
    set "oc=!sl!"
    call :ordc
    set "xv=!ov!"
    set "xt=3"
    set "xq=c"
    set "xn="
    %PUSH%
    exit /b 0
  )
  if "!sn!"=="1" if "!sone:~0,1!"=="C" (
    set "xv=!sone:~1!"
    set "xt=3"
    set "xq=c"
    set "xn="
    %PUSH%
    exit /b 0
  )
  if defined sl (
    set /a nk+=1
    >>"%KF%" echo(::@K!nk!:.!sl!
    set "sx=!sx!!@B!@K!nk!:~1!@B!"
  )
  set "xv=!sx!"
  set "xt=4"
  set "xq=c"
  set "xn="
  %PUSH%
  exit /b 0
)

rem ordc: compile-time ord of the character in oc -> ov
:ordc
(
  set "ov="
  if "!oc!"==" " set "ov=32"
  if "!oc!"=="!@B!" set "ov=33"
  if "!oc!"=="!@Q!" set "ov=34"
  if "!oc!"==":" set "ov=58"
  if "!oc!"==";" set "ov=59"
  if "!oc!"=="=" set "ov=61"
  if "!oc!"=="!@C!" set "ov=94"
  if "!oc!"=="!TAB!" set "ov=9"
  if not defined ov for /f "delims=" %%# in ("!oc!") do set "ov=!@O%%#!"
  if not defined ov set "ov=63"
  if !ov! GEQ 65 if !ov! LEQ 90 for %%# in (!ov!) do if not "!oc!"=="!@C%%#:~1!" set /a ov+=32
  exit /b 0
)

rem setlit: [a, b..c] -> operand of type 99, XV = id of the list SL<id>
:setlit
set /a dp+=1
(
  set /a nsl+=1
  set "sid%dp%=!nsl!"
  set "SLN!nsl!=0"
  %ADV%
  for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O]" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O]" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O]" (
    call :expr
    %POP%
    %IFOP%
    for %%S in (!sid%dp%!) do (
      set /a SLN%%S+=1
      set /a "sli%dp%=SLN%%S"
      set "SLA%%S_!sli%dp%!=!io!"
      set "SLB%%S_!sli%dp%!=!io!"
    )
    if "!tk!!tv!"=="O.." (
      %ADV%
      call :expr
      %POP%
      %IFOP%
      for %%S in (!sid%dp%!) do set "SLB%%S_!sli%dp%!=!io!"
    )
    if "!tk!!tv!"=="O," %ADV%
  )
  %ADV%
  set "xv=!sid%dp%!"
  set "xt=99"
  set "xq=c"
  set "xn="
  %PUSH%
  set /a dp-=1
  exit /b 0
)

rem identop: identifier in an expression
:identop
set /a dp+=1
(
  set "wfn=!tv!" & %WITHF%
  set "fs="
  set "ik%dp%=W"
  if not defined wf (
    set "lkn=!tv!" & %LOOKUP%
    set "ik%dp%=B"
    if defined fs for %%S in (!fs!) do set "ik%dp%=!YK%%S!"
  )
  set "if%dp%=!fs!"
  if "!ik%dp%!"=="B" if defined MOT for %%T in (!MOT!) do if defined TM%%T_!tv! set "ik%dp%=M"
  if "!ik%dp%!"=="B" if /i "!tv!"=="inherited" set "ik%dp%=H"
  if "!ik%dp%!"=="M" (
    for %%T in (!MOT!) do for %%N in (!tv!) do (
      set "mcs=!TM%%T_%%N!"
      set "mcv=!TMV%%T_%%N!"
    )
    set "mco=!@B!!CP!self!@B!"
    call :methcall
    set /a dp-=1
    exit /b 0
  )
  if "!ik%dp%!"=="H" (
    %ADV%
    for %%T in (!MOT!) do for %%P in (!TPAR%%T!) do for %%N in (!tv!) do set "mcs=!TM%%P_%%N!"
    set "mcv="
    set "mco=!@B!!CP!self!@B!"
    call :methcall
    set /a dp-=1
    exit /b 0
  )
  if "!ik%dp%!"=="W" (
    call :desig
    if "!dk!"=="m" (call :methcall) else call :readdesig
  ) else if "!ik%dp%!"=="V" (
    call :desig
    if "!dk!"=="m" (call :methcall) else call :readdesig
  ) else if "!ik%dp%!"=="P" (
    call :desig
    if "!dk!"=="m" (call :methcall) else call :readdesig
  ) else if "!ik%dp%!"=="C" (
    for %%S in (!fs!) do (
      set "xv=!YV%%S!"
      set "xt=!YT%%S!"
    )
    set "xq=c"
    set "xn="
    %PUSH%
    %ADV%
    if "!tk!!tv!"=="O[" call :cindex
  ) else if "!ik%dp%!"=="E" (
    for %%S in (!fs!) do (
      set "xv=!YV%%S!"
      set "xt=!YT%%S!"
    )
    set "xq=c"
    set "xn="
    %PUSH%
    %ADV%
  ) else if "!ik%dp%!"=="F" (
    call :callsub !if%dp%!
    if "!tk!!tv!"=="O^" call :derefres
  ) else if "!ik%dp%!"=="Q" (
    call :callsub !if%dp%!
    if "!tk!!tv!"=="O^" call :derefres
  ) else if "!ik%dp%!"=="T" (
    for %%S in (!fs!) do set "ct%dp%=!YT%%S!"
    %ADV%
    %ADV%
    call :expr
    %ADV%
    for %%X in (!xsp!) do set "XT%%X=!ct%dp%!"
  ) else (
    call :bfunc
  )
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem Designators: dn (name), dd (0: dn is the variable name; 1: dn is a
rem variable that holds the name), dt (type), dk (v: variable; c: char of a
rem string, base in sbn/sbd, index if-operand in sbi).
rem ===========================================================================
:desig
set /a dp+=1
(
  set "dk%dp%=v"
  set "ds%dp%="
  set "dg%dp%=!tv!"
  set "wfn=!tv!" & %WITHF%
  if defined DPREN (
    rem designator that starts from a pointer value: f(x)^.field
    set "dn%dp%=!DPREN!"
    set "dd%dp%=0"
    set "dt%dp%=!DPRET!"
  ) else if defined wf (
    for %%W in (!wf!) do (
      set "dn%dp%=!WSN%%W!"
      set "dd%dp%=!WSD%%W!"
      set "dr%dp%=!WST%%W!"
    )
    for %%T in (!dr%dp%!) do for %%F in (!dg%dp%!) do set "dt%dp%=!TF%%T_%%F!"
    if "!dd%dp%!"=="0" (set "dn%dp%=!dn%dp%!_!dg%dp%!") else (
      %TMP%
      echo(set "!tn!=!@B!!dn%dp%!!@B!_!dg%dp%!"
      set "dn%dp%=!tn!"
    )
  ) else (
    set "lkn=!tv!" & %LOOKUP%
    if not defined fs call :err "unknown identifier '!tv!'"
    for %%S in (!fs!) do (
      set "dy%dp%=!YK%%S!"
      set "dt%dp%=!YT%%S!"
      set "dl%dp%=!YL%%S!"
    )
    for %%S in (!fs!) do set "ds%dp%=!YSTD%%S!"
    if "!dy%dp%!"=="F" (
      for %%S in (!fs!) do set /a "dl%dp%=YL%%S+1"
      set "pl=!dl%dp%!" & %PFX%
      set "dn%dp%=!px!$r"
      for %%S in (!fs!) do set "dt%dp%=!YR%%S!"
      set "dd%dp%=0"
    ) else (
      if not "!dy%dp%!"=="V" if not "!dy%dp%!"=="P" call :err "variable expected but '!tv!' found"
      set "pl=!dl%dp%!" & %PFX%
      for %%S in (!fs!) do set "dn%dp%=!px!!YN%%S!"
      set "dd%dp%=0"
      if "!dy%dp%!"=="P" set "dd%dp%=1"
    )
  )
  if defined DPREN (set "DPREN=") else (
    %ADV%
  )
  for /l %%_ in (1,1,4) do if "!dk%dp%!"=="v" if "!tk!"=="O" for /l %%_ in (1,1,4) do if "!dk%dp%!"=="v" (
    for %%C in (!dt%dp%!) do set "dc%dp%=!TC%%C!"
    if "!tk!!tv!"=="O[" (
      if "!dc%dp%!"=="S" (
        %ADV%
        call :expr
        %POP%
        %IFOP%
        set "si%dp%=!io!"
        set "dk%dp%=c"
        %ADV%
      ) else (
        for /l %%_ in (1,1,3) do if not "!tk!!tv!"=="O]" for /l %%_ in (1,1,3) do if not "!tk!!tv!"=="O]" (
          %ADV%
          call :expr
          %POP%
          for %%C in (!dt%dp%!) do set "dlo%dp%=!TLO%%C!"
          set "dcv%dp%="
          for %%C in (!dt%dp%!) do if defined TCL%%C for %%L in (!TCL%%C!) do (
            set "pl=!YL%%L!"
            %PFX%
            set "dcv%dp%=!px!!YN%%L!"
          )
          if defined dcv%dp% (
            set "xv=(!xv!-!dcv%dp%!)"
            set "xq=e"
          ) else           if "!xq!"=="c" (
            set /a "xv=!xv!-!dlo%dp%!"
          ) else if not "!dlo%dp%!"=="0" (
            set "xv=(!xv!-!dlo%dp%!)"
            set "xq=e"
          )
          if defined DIRR call :rangechk !dt%dp%!
          if "!dd%dp%!!xq!"=="0c" (set "dn%dp%=!dn%dp%!_!xv!") else (
            if not "!xq!"=="c" if not "!xq!"=="s" call :mat
            set "dix=!@B!!xn!!@B!"
            if "!xq!"=="c" set "dix=!xv!"
            %TMP%
            if "!dd%dp%!"=="0" (echo(set "!tn!=!dn%dp%!_!dix!") else echo(set "!tn!=!@B!!dn%dp%!!@B!_!dix!"
            set "dn%dp%=!tn!"
            set "dd%dp%=1"
          )
          for %%C in (!dt%dp%!) do set "dt%dp%=!TEL%%C!"
        )
        %ADV%
      )
    ) else if "!tk!!tv!"=="O." (
      %ADV%
      set "dq%dp%="
      for %%C in (!dt%dp%!) do for %%F in (!tv!) do set "dq%dp%=!TF%%C_%%F!"
      if not defined dq%dp% for %%C in (!dt%dp%!) do for %%F in (!tv!) do if defined TM%%C_%%F (
        set "dk%dp%=m"
        set "dmm%dp%=!TM%%C_%%F!"
        set "dmv%dp%=!TMV%%C_%%F!"
        set "dq%dp%=m"
      )
      if not defined dq%dp% call :err "unknown field '!tv!'"
      if not "!dk%dp%!"=="m" (
      set "dt%dp%=!dq%dp%!"
      if "!dd%dp%!"=="0" (set "dn%dp%=!dn%dp%!_!tv!") else (
        %TMP%
        echo(set "!tn!=!@B!!dn%dp%!!@B!_!tv!"
        set "dn%dp%=!tn!"
      )
      %ADV%
      )
    ) else if "!tk!!tv!!dc%dp%!"=="O^F" (
      %ADV%
      set "dk%dp%=f"
    ) else if "!tk!!tv!"=="O^" (
      %ADV%
      for %%C in (!dt%dp%!) do set "dpn%dp%=!TPN%%C!"
      set "lkn=!dpn%dp%!" & %LOOKUP%
      for %%S in (!fs!) do set "dt%dp%=!YT%%S!"
      %TMP%
      if "!dd%dp%!"=="0" (echo(set "!tn!=H!@B!!dn%dp%!!@B!") else echo(for !@P!!@P!# in (!@B!!dn%dp%!!@B!^) do set "!tn!=H!@B!!@P!!@P!#!@B!"
      set "dn%dp%=!tn!"
      set "dd%dp%=1"
    ) else set "dk%dp%=d"
  )
  set "dstd=!ds%dp%!"
  set "dk=v"
  if "!dk%dp%!"=="c" (
    set "dk=c"
    set "sbn=!dn%dp%!"
    set "sbd=!dd%dp%!"
    set "sbi=!si%dp%!"
    set "dt=3"
  ) else set "dt=!dt%dp%!"
  if "!dk%dp%!"=="f" (
    set "dk=f"
    set "sbn=!dn%dp%!"
    set "sbd=!dd%dp%!"
    set "dt=3"
  )
  if "!dk%dp%!"=="m" (
    set "dk=m"
    set "mcs=!dmm%dp%!"
    set "mcv=!dmv%dp%!"
    if "!dd%dp%!"=="0" (set "mco=!dn%dp%!") else set "mco=!@B!!dn%dp%!!@B!"
  )
  set "dn=!dn%dp%!"
  set "dd=!dd%dp%!"
  set /a dp-=1
  exit /b 0
)

rem rangechk ARRAYTYPE: {$R+} check of the popped index offset x* (0..hi-lo)
:rangechk
(
  set "dhm="
  if not "!TDY%1!"=="1" set /a "dhm=THI%1-TLO%1"
  if defined dhm (
    if "!xq!"=="c" (
      if !xv! LSS 0 call :err "array index out of range"
      if !xv! GTR !dhm! call :err "array index out of range"
    ) else (
      if not "!xq!"=="s" call :mat
      set "USE_RCHK=1"
      echo(if !@B!!xn!!@B! LSS 0 call :@rerr
      echo(if !@B!!xn!!@B! GTR !dhm! call :@rerr
    )
  )
  exit /b 0
)

rem readdesig: push the value of the designator
:readdesig
(
  for %%C in (!dt!) do set "rc=!TC%%C!"
  if "!dk!"=="f" (
    set "fbn=!sbn!"
    set "fbd=!sbd!"
    set "fbs=!dstd!"
    call :fbufop peek
    call :copylib ORD
    %TMP%
    echo(set "!tn!=!@B!@rd!@B!"
    set "xv=!tn!" & set "xt=3" & set "xq=s" & set "xn=!tn!"
    %PUSH%
    exit /b 0
  )
  if "!rc!"=="R" set "rc=S"
  if "!rc!"=="T" set "rc=S"
  if "!dk!"=="c" if "!sbi!"=="0" (
    if "!sbd!"=="0" (echo(set "@s=!@B!!sbn!!@B!") else echo(for !@P!!@P!# in (!@B!!sbn!!@B!^) do set "@s=!@B!!@P!!@P!#!@B!"
    call :copylib STRLEN
    %TMP%
    echo(set "!tn!=!@B!@n!@B!"
    set "xv=!tn!" & set "xt=3" & set "xq=s" & set "xn=!tn!"
    %PUSH%
    exit /b 0
  )
  if "!dk!"=="c" (
    %TMP%
    set "ri=!tn!"
    echo(set /a "!tn!=!sbi!"
    if "!sbd!"=="0" (echo(set "@sq=.!@B!!sbn!!@B!") else echo(for !@P!!@P!# in (!@B!!sbn!!@B!^) do set "@sq=.!@B!!@P!!@P!#!@B!"
    echo(for !@P!!@P!# in (!@B!!ri!!@B!^) do set "@ch=!@B!@sq:~!@P!!@P!#,1!@B!"
    call :copylib ORD
    %TMP%
    echo(set "!tn!=!@B!@rd!@B!"
    set "xv=!tn!"
    set "xt=3"
    set "xq=s"
    set "xn=!tn!"
  ) else if "!rc!"=="S" (
    if "!dd!"=="0" (
      set "xv=!@B!!dn!!@B!"
      set "xn=!dn!"
    ) else (
      %TMP%
      echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set "!tn!=!@B!!@P!!@P!#!@B!"
      set "xv=!@B!!tn!!@B!"
      set "xn=!tn!"
    )
    set "xt=!dt!"
    set "xq=s"
  ) else if "!rc!"=="A" (
    set "xv=!dn!"
    set "xt=!dt!"
    set "xq=n"
    if "!dd!"=="1" set "xq=d"
    set "xn="
  ) else if "!rc!"=="C" (
    set "xv=!dn!"
    set "xt=!dt!"
    set "xq=n"
    if "!dd!"=="1" set "xq=d"
    set "xn="
  ) else (
    if "!dd!"=="0" (
      set "xv=!dn!"
      set "xn=!dn!"
    ) else (
      %TMP%
      echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set /a "!tn!=!@P!!@P!#"
      set "xv=!tn!"
      set "xn=!tn!"
    )
    set "xt=!dt!"
    set "xq=s"
  )
  %PUSH%
  exit /b 0
)

rem assign: designator (d*) := value on the operand stack
:assign
(
  %POP%
  if "!dk!"=="f" (
    echo(set /a "@PB=!xv!"
    exit /b 0
  )
  for %%C in (!dt!) do set "ac=!TC%%C!"
  if "!ac!"=="A" for %%C in (!xt!) do if not "!TC%%C!"=="A" (
    call :isca !dt!
    if "!ica!"=="1" (
      if "!dd!"=="0" (set "cfn=!dn!") else set "cfn=!@B!!dn!!@B!"
      set "cft=!dt!"
      call :strtoca
      exit /b 0
    )
  )
  if "!ac!"=="R" set "ac=S"
  if "!ac!"=="T" (
    call :setval
    set "ac=S"
  )
  if "!dk!"=="c" (
    call :chtext
    %TMP%
    set "ri=!tn!"
    echo(set /a "!tn!=!sbi!-1"
    %TMP%
    echo(set /a "!tn!=!ri!+2"
    if "!sbd!"=="0" (
      echo(set "@sq=.!@B!!sbn!!@B!"
      echo(for /f "tokens=1,2" !@P!!@P!a in ("!@B!!ri!!@B! !@B!!tn!!@B!"^) do set "!sbn!=!@B!@sq:~1,!@P!!@P!a!@B!!xv!!@B!@sq:~!@P!!@P!b!@B!"
    ) else (
      echo(for !@P!!@P!# in (!@B!!sbn!!@B!^) do set "@sq=.!@B!!@P!!@P!#!@B!"
      echo(for /f "tokens=1-3" !@P!!@P!a in ("!@B!!sbn!!@B! !@B!!ri!!@B! !@B!!tn!!@B!"^) do set "!@P!!@P!a=!@B!@sq:~1,!@P!!@P!b!@B!!xv!!@B!@sq:~!@P!!@P!c!@B!"
    )
  ) else if "!ac!"=="S" (
    call :convert !dt!
    if "!dd!"=="0" (echo(set "!dn!=!xv!") else echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set "!@P!!@P!#=!xv!"
    for %%C in (!dt!) do if defined TSL%%C (
      if "!dd!"=="0" (echo(if defined !dn! set "!dn!=!@B!!dn!:~0,!TSL%%C!!@B!") else echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do if defined !@P!!@P!# set "!@P!!@P!#=!@B!!@P!!@P!#:~0,!TSL%%C!!@B!"
    )
  ) else if "!ac!"=="A" (
    call :copyval
  ) else if "!ac!"=="C" (
    call :copyval
  ) else (
    if "!xq!"=="c" (
      if "!dd!"=="0" (echo(set "!dn!=!xv!") else echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set "!@P!!@P!#=!xv!"
    ) else (
      if "!dd!"=="0" (echo(set /a "!dn!=!xv!") else echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set /a "!@P!!@P!#=!xv!"
    )
    for %%C in (!dt!) do if defined TW%%C call :wrap16
  )
  exit /b 0
)

rem wrap16: 16-bit wrap-around of the designator d* (Turbo Pascal integer)
:wrap16
(
  if "!dd!"=="0" (echo(set /a "!dn!=((!dn!+32768)!@A!65535)-32768") else echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set /a "!@P!!@P!#=((!@P!!@P!#+32768)!@A!65535)-32768"
  exit /b 0
)

rem copyval: composite assignment, destination d*, source x*
:copyval
(
  if "!dd!"=="0" (set "ecd=!dn!") else set "ecd=!@B!!dn!!@B!"
  if "!xq!"=="d" (set "ecs=!@B!!xv!!@B!") else set "ecs=!xv!"
  set "ect=!dt!"
  call :emitcopy
  exit /b 0
)

rem emitcopy: one generated line copying a composite of type ect from the
rem name ecs to the name ecd (both texts, may contain !var! and %SP%).
:emitcopy
(
  set "ecl=abcdefghijklmnopqrstuvwxyz"
  set "eci1="
  call :ecin !ect! 1
  echo(for /f "tokens=1,2" !@P!!@P!# in ("!ecd! !ecs!"^) do !eci1!
  exit /b 0
)

rem ecin TYPE DEPTH: inner copy code into eci<DEPTH>; suffix in ecx<DEPTH>
:ecin
(
  set "ecu=!TC%1!"
  if "%2"=="1" set "ecx1="
  if "!ecu!"=="A" (
    set /a "ecn=THI%1-TLO%1, ecj=%2+1, eck=%2-1"
    for %%K in (!eck!) do set "ecv=!ecl:~%%K,1!"
    for %%J in (!ecj!) do (
      set "ecx%%J=!ecx%2!_!@P!!@P!!ecv!"
      set "ecs%2=for /l !@P!!@P!!ecv! in (0,1,!ecn!) do "
      call :ecin !TEL%1! %%J
      set "eci%2=!ecs%2!!eci%%J!"
    )
  ) else if "!ecu!"=="C" (
    set "eci%2=("
    set "ecf%2="
    for %%F in (!TFL%1!) do (
      set "ecx9%2=!ecx%2!"
      set /a "ecj=%2+1"
      for %%J in (!ecj!) do (
        set "ecx%%J=!ecx%2!_%%F"
        call :ecin !TF%1_%%F! %%J
        set "eci%2=!eci%2!!ecf%2!!eci%%J!"
      )
      set "ecf%2= !@A! "
    )
    set "eci%2=!eci%2!!@R!"
  ) else (
    set "eci%2=set "!@P!!@P!#!ecx%2!=!@B!!@P!!@P!$!ecx%2!!@B!""
  )
  exit /b 0
)

rem ===========================================================================
rem Calls of user procedures and functions
rem callsub SYM: parse the arguments, emit the call, push a function result.
rem ===========================================================================
:callsub
set /a dp+=1
(
  set "cf%dp%=%1"
  set "cn%dp%=!YA%1!"
  set "cl%dp%="
  set "cb%dp%=1"
  set "cj%dp%="
  set "co%dp%="
  if defined CSELF (
    set "cl%dp%=!@A! set "A1=!CSELF!""
    set "cb%dp%=2"
    set "cj%dp%=!CVIRT!"
    set "co%dp%=!CSELF!"
    set "CSELF="
    set "CVIRT="
  )
  %ADV%
  if "!tk!!tv!"=="O(" (
    %ADV%
    for /l %%I in (!cb%dp%!,1,!cn%dp%!) do (
      for %%F in (!cf%dp%!) do set "cp%dp%=!YA%%F_%%I!"
      for %%P in (!cp%dp%!) do (
        set "cm%dp%=!YK%%P!"
        set "ct%dp%=!YT%%P!"
      )
      set "cx%dp%="
      if "!cm%dp%!"=="Q" (
        set "lkn=!tv!" & %LOOKUP%
        if not defined fs call :err "routine name expected for a procedural parameter"
        for %%S in (!fs!) do if "!YK%%S!"=="Q" (
          set "pl=!YL%%S!"
          %PFX%
          set "ca%dp%=!@B!!px!!YN%%S!!@B!"
        ) else set "ca%dp%=!YX%%S!"
        %ADV%
      ) else       if "!cm%dp%!"=="P" (
        call :desig
        if "!dd!"=="0" (set "ca%dp%=!dn!") else set "ca%dp%=!@B!!dn!!@B!"
        for %%C in (!ct%dp%!) do if "!TOP%%C!"=="1" (
          for %%D in (!dt!) do (
            set "cy=!TDY%%D!"
            set /a "cz=THI%%D-TLO%%D+1"
          )
          if "!cy!"=="1" (set "cx%dp%=!@B!!dn!#n!@B!") else set "cx%dp%=!cz!"
          set "cw%dp%=0"
          for %%D in (!dt!) do if not "!TDY%%D!"=="1" set "cw%dp%=!TLO%%D!"
        )
      ) else (
        call :expr
        %POP%
        call :convert !ct%dp%!
        for %%C in (!ct%dp%!) do set "cc%dp%=!TC%%C!"
        if "!cc%dp%!"=="R" set "cc%dp%=S"
        if "!cc%dp%!"=="T" (
          call :setval
          set "cc%dp%=S"
        )
        if "!cc%dp%!"=="S" (set "ca%dp%=!xv!") else if "!cc%dp%!"=="A" (
          if "!xq!"=="d" (set "ca%dp%=!@B!!xv!!@B!") else set "ca%dp%=!xv!"
        ) else if "!cc%dp%!"=="C" (
          if "!xq!"=="d" (set "ca%dp%=!@B!!xv!!@B!") else set "ca%dp%=!xv!"
        ) else (
          if not "!xq!"=="c" if not "!xq!"=="s" call :mat
          if "!xq!"=="c" (set "ca%dp%=!xv!") else set "ca%dp%=!@B!!xn!!@B!"
        )
      )
      set "cl%dp%=!cl%dp%!!@A! set "A%%I=!ca%dp%!""
      if defined cx%dp% set "cl%dp%=!cl%dp%!!@A! set "A%%In=!cx%dp%!""
      if defined cx%dp% set "cl%dp%=!cl%dp%!!@A! set "A%%Il=!cw%dp%!""
      if "!tk!!tv!"=="O," %ADV%
    )
    if not "!tk!!tv!"=="O)" call :err "')' expected after arguments"
    %ADV%
  )
  set "cr%dp%="
  for /l %%L in (1,1,!lev!) do (
    if %%L LSS !lev! (set "cr%dp%=!cr%dp%!!@A! set "D%%L=!@P!D%%L!@P!"") else if defined NEST!sc! set "cr%dp%=!cr%dp%!!@A! set "D%%L=!CFR!""
  )
  set "cvm%dp%=0"
  set "cve%dp%=1"
  if defined VMP if "!cf%dp%!"=="!VMP!" set "cvm%dp%=1"
  if defined VMGR for %%F in (!cf%dp%!) do if "!YG%%F!"=="!VMGR!" (
    set "cvm%dp%=1"
    set "cve%dp%=!YE%%F!"
  )
  if "!cvm%dp%!"=="1" (
    set /a vsn+=1
    echo(set "!CP!$c=!vsn!"
    echo(set /a SP=!CFR!+1!cl%dp%! !@A! set "!VPC!=!cve%dp%!"
    call :vseg !vsn!
  ) else (
    for %%F in (!cf%dp%!) do (
      set "cxl=!YX%%F!"
      if "!YK%%F!"=="Q" (
        set "pl=!YL%%F!"
        %PFX%
        set "cxl=!@B!!px!!YN%%F!!@B!"
      )
    )
    if defined cj%dp% (
      echo(for !@P!!@P!# in (!co%dp%!^) do for !@P!!@P!$ in (!@B!!@P!!@P!#_$vmt!@B!^) do set "@VMX=!@B!@VM!@P!!@P!$_!cj%dp%!!@B!"
      set "cxl=!@B!@VMX!@B!"
    )
    echo(set /a SP=!CFR!+1!cl%dp%! !@A! call :!cxl! !@A! set "SP=!CFR!"!cr%dp%!
    if defined NLG call :gtcheck
  )
  for %%F in (!cf%dp%!) do if not "!YR%%F!"=="0" (
    %TMP%
    set "xt=!YR%%F!"
    for %%C in (!xt!) do set "cc%dp%=!TC%%C!"
    set "xq=s"
    if "!cc%dp%!"=="A" set "xq=n"
    if "!cc%dp%!"=="C" set "xq=n"
    if "!xq!"=="n" (
      set "ecd=!tn!" & set "ecs=@RVC" & set "ect=!xt!"
      call :emitcopy
      set "xv=!tn!"
    ) else (
      echo(set "!tn!=!@B!RV!@B!"
      if "!cc%dp%!"=="O" (set "xv=!tn!") else set "xv=!@B!!tn!!@B!"
    )
    set "xn=!tn!"
    %PUSH%
  )
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem Built-in procedures (statement position)
rem ===========================================================================
:bproc
(
  set "bn=!tv!"
  if /i "!bn!"=="writeln" (call :b_write 1) else if /i "!bn!"=="write" (call :b_write 0) else if /i "!bn!"=="readln" (call :b_read 1) else if /i "!bn!"=="read" (call :b_read 0) else if /i "!bn!"=="inc" (call :b_incdec +) else if /i "!bn!"=="dec" (call :b_incdec -) else if /i "!bn!"=="break" (
    if not defined LW call :err "break outside of a loop"
    echo(set "!LW!=0"
    set "JF=1"
    %ADV%
  ) else if /i "!bn!"=="continue" (
    if not defined LW call :err "continue outside of a loop"
    echo(set "!LW!=2"
    set "JF=1"
    %ADV%
  ) else if /i "!bn!"=="exit" (
    %ADV%
    if "!tk!!tv!"=="O(" (
      %ADV%
      call :expr
      %POP%
      for %%L in (!lev!) do if not "!FCUR%%L!"=="" for %%F in (!FCUR%%L!) do call :convert !YR%%F!
      echo(set "!CP!$r=!xv!"
      %ADV%
    )
    call :exitcode
  ) else if /i "!bn!"=="halt" (
    %ADV%
    if "!tk!!tv!"=="O(" (
      %ADV%
      call :expr
      %POP%
      %ADV%
    )
    echo(if defined OUT ^<nul set /p "=!@B!OUT!@B!"
    set "USE_HALT=1"
    echo(call :@halt 2^>nul
  ) else if /i "!bn!"=="new" (
    %ADV%
    %ADV%
    call :desig
    echo(set /a "@HP+=1"
    if "!dd!"=="0" (echo(set "!dn!=!@B!@HP!@B!") else echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set "!@P!!@P!#=!@B!@HP!@B!"
    if "!tk!!tv!"=="O," if "!dd!"=="0" (
      %ADV%
      for %%C in (!dt!) do set "nw_=!TPN%%C!"
      set "lkn=!nw_!" & %LOOKUP%
      for %%S in (!fs!) do for %%T in (!YT%%S!) do for %%N in (!tv!) do (
        set "mcs=!TM%%T_%%N!"
        set "mcv="
      )
      set "mco=H!@B!!dn!!@B!"
      if defined mcs call :methcall
    )
    for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="O)" %ADV%
    %ADV%
  ) else if /i "!bn!"=="dispose" (
    %ADV%
    %ADV%
    call :desig
    for %%C in (!dt!) do set "dz_=!TPN%%C!"
    set "lkn=!dz_!" & %LOOKUP%
    set "dzl="
    if defined fs for %%S in (!fs!) do for %%T in (!YT%%S!) do for %%F in (!TFL%%T!) do set "dzl=!dzl! !@A! set "H!@P!!@P!#_%%F=""
    if defined dzl if "!dd!"=="0" (
      set "dzn=!@B!!dn!!@B!"
      echo(for !@P!!@P!# in (!dzn!^) do (set "@_=."!dzl!!@R!
    )
    for /l %%_ in (1,1,16) do if not "!tk!!tv!"=="O)" %ADV%
    %ADV%
  ) else if /i "!bn!"=="randomize" (
    %ADV%
  ) else if /i "!bn!"=="clrscr" (
    set "USE_CRT=1"
    echo(if not defined @ESC call :@crtinit
    echo(set "OUT=!@B!OUT!@B!!@B!@ESC!@B![2J!@B!@ESC!@B![H"
    %ADV%
  ) else if /i "!bn!"=="gotoxy" (
    set "USE_CRT=1"
    %ADV%
    %ADV%
    call :expr
    %POP%
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    if "!xq!"=="c" (set "gx_=!xv!") else set "gx_=!@B!!xn!!@B!"
    %ADV%
    call :expr
    %POP%
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    if "!xq!"=="c" (set "gy_=!xv!") else set "gy_=!@B!!xn!!@B!"
    %ADV%
    echo(if not defined @ESC call :@crtinit
    echo(set "OUT=!@B!OUT!@B!!@B!@ESC!@B![!gy_!;!gx_!H"
  ) else if /i "!bn!"=="textcolor" (call :b_color 0) else if /i "!bn!"=="textbackground" (call :b_color 1) else if /i "!bn!"=="delay" (
    %ADV%
    %ADV%
    call :expr
    %POP%
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    if "!xq!"=="c" (set "gx_=!xv!") else set "gx_=!@B!!xn!!@B!"
    %ADV%
    echo(if defined OUT (^<nul set /p "=!@B!OUT!@B!" !@A! set "OUT="!@R!
    echo(if !gx_! GTR 0 !@P!SystemRoot!@P!\System32\ping.exe -n 1 -w !gx_! 192.0.2.1 ^>nul
  ) else if /i "!bn!"=="window" (
    for /l %%_ in (1,1,32) do if not "!tk!!tv!"=="O)" %ADV%
    %ADV%
  ) else if /i "!bn!"=="clreol" (
    %ADV%
  ) else if /i "!bn!"=="nosound" (
    %ADV%
  ) else if /i "!bn!"=="sound" (
    for /l %%_ in (1,1,32) do if not "!tk!!tv!"=="O)" %ADV%
    %ADV%
  ) else if /i "!bn!"=="normvideo" (
    %ADV%
  ) else if /i "!bn!"=="highvideo" (
    %ADV%
  ) else if /i "!bn!"=="lowvideo" (
    %ADV%
  ) else if /i "!bn!"=="blockread" (call :b_block R) else if /i "!bn!"=="blockwrite" (call :b_block W) else if /i "!bn!"=="pack" (call :b_pack 0) else if /i "!bn!"=="unpack" (call :b_pack 1) else if /i "!bn!"=="get" (call :b_getput get) else if /i "!bn!"=="put" (call :b_getput put) else if /i "!bn!"=="page" (call :b_getput page) else if /i "!bn!"=="assign" (call :b_file assign) else if /i "!bn!"=="reset" (call :b_file reset) else if /i "!bn!"=="rewrite" (call :b_file rewrite) else if /i "!bn!"=="append" (call :b_file append) else if /i "!bn!"=="close" (call :b_file close) else if /i "!bn!"=="erase" (call :b_file erase) else if /i "!bn!"=="flush" (call :b_file flush) else if /i "!bn!"=="seek" (call :b_file seek) else if /i "!bn!"=="setlength" (
    %ADV%
    %ADV%
    call :desig
    set "sn_=!dn!"
    set "sd_=!dd!"
    %ADV%
    call :expr
    %POP%
    if "!sd_!"=="0" (echo(set /a "!sn_!#n=!xv!") else echo(for !@P!!@P!# in (!@B!!sn_!!@B!^) do set /a "!@P!!@P!##n=!xv!"
    %ADV%
  ) else if /i "!bn!"=="include" (call :b_incl 0) else if /i "!bn!"=="exclude" (call :b_incl 1) else if /i "!bn!"=="str" (call :b_str) else if /i "!bn!"=="val" (call :b_val) else if /i "!bn!"=="delete" (call :b_delete) else if /i "!bn!"=="insert" (call :b_insert) else (
    for %%W in (inline intr msdos port mem) do if /i "!bn!"=="%%W" call :err "'%%W' is not available in a batch program"
    call :err "unknown identifier '!bn!'"
  )
  exit /b 0
)

rem exitcode: leave the current procedure (or the program)
:exitcode
(
  if "!lev!"=="0" (
    echo(if defined OUT ^<nul set /p "=!@B!OUT!@B!"
    echo(exit /b 0
  ) else (
    for %%L in (!lev!) do for %%F in (!FCUR%%L!) do call :retval %%F
    echo(exit /b 0
  )
  exit /b 0
)

rem b_write LN
:b_write
set /a dp+=1
(
  set "wl%dp%=%1"
  set "wf%dp%="
  %ADV%
  if "!tk!!tv!"=="O(" (
    %ADV%
    if /i "!tk!!tv!"=="Ioutput" (
      %ADV%
      if "!tk!!tv!"=="O," %ADV%
    )
    call :isfile
    if "!isf!"=="1" (
      call :desig
      call :fsel
      set "wf%dp%=!fsx!"
      echo(set "@FB="
      if "!tk!!tv!"=="O," %ADV%
      for %%C in (!dt!) do if "!TFB%%C!"=="1" (
        set "USE_BFILE=1"
        set "bet=!TEL%%C!"
        call :b_bio W
        set "wf%dp%="
        set "wl%dp%=0"
        set "wb%dp%=1"
      )
    )
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" (
      call :expr
      %POP%
      for %%C in (!xt!) do (
        set "wc%dp%=!TC%%C!"
        set "wo%dp%=!TO%%C!"
      )
      if "!wc%dp%!"=="A" (
        call :isca !xt!
        if "!ica!"=="1" (
          call :catostr
          set "wc%dp%=S"
        )
      )
      if "!wc%dp%!"=="R" (
        call :wreal
        set "wx%dp%=!@B!@w!@B!"
      ) else if "!wc%dp%!"=="S" (set "wx%dp%=!xv!") else if "!wo%dp%!"=="B" (
        if "!xq!"=="c" (
          if "!xv!"=="0" (set "wx%dp%=FALSE") else set "wx%dp%=TRUE"
        ) else (
          %IFOP%
          echo(if !io!==0 (set "@w=FALSE"!@R! else set "@w=TRUE"
          set "wx%dp%=!@B!@w!@B!"
        )
      ) else if "!wo%dp%!"=="C" (
        call :chtext
        set "wx%dp%=!xv!"
      ) else if "!wo%dp%!"=="E" (
        for %%C in (!xt!) do set "we%dp%=!TEN%%C!"
        if not "!xq!"=="c" if not "!xq!"=="s" call :mat
        if "!xq!"=="c" (set "wx%dp%=!@B!@E!we%dp%!_!xv!:~1!@B!") else (
          echo(for !@P!!@P!# in (!@B!!xn!!@B!^) do set "@w=!@B!@E!we%dp%!_!@P!!@P!#:~1!@B!"
          set "wx%dp%=!@B!@w!@B!"
        )
      ) else (
        if not "!xq!"=="c" if not "!xq!"=="s" call :mat
        if "!xq!"=="c" (set "wx%dp%=!xv!") else set "wx%dp%=!@B!!xn!!@B!"
      )
      if not "!wc%dp%!"=="R" if "!tk!!tv!"=="O:" (
        %ADV%
        call :expr
        %POP%
        set "ww%dp%=!xv!"
        set "wq%dp%=!xq!"
        if "!tk!!tv!"=="O:" (
          %ADV%
          call :expr
          %POP%
        )
        echo(set "@w=!wx%dp%!"
        if "!wq%dp%!"=="c" (
          if !ww%dp%! GTR 0 (
            set /a "wm%dp%=ww%dp%-1"
            set "wsp%dp%="
            for /l %%_ in (1,1,!ww%dp%!) do set "wsp%dp%=!wsp%dp%! "
            echo(if "!@B!@w:~!wm%dp%!,1!@B!"=="" (set "@w=!wsp%dp%!!@B!@w!@B!" !@A! set "@w=!@B!@w:~-!ww%dp%!!@B!"!@R!
          )
        ) else (
          set "xv=!ww%dp%!"
          set "xq=!wq%dp%!"
          if not "!xq!"=="c" if not "!xq!"=="s" call :mat
          set "USE_PAD=1"
          echo(set /a "@wn=!xv!"
          echo(call :@pad
        )
        set "wx%dp%=!@B!@w!@B!"
      )
      if defined wf%dp% (echo(set "@FB=!@B!@FB!@B!!wx%dp%!") else echo(set "OUT=!@B!OUT!@B!!wx%dp%!"
      if "!tk!!tv!"=="O," %ADV%
    )
    %ADV%
  )
  if defined wf%dp% (
    echo(!wf%dp%!
    if "!wl%dp%!"=="1" (echo(call :@fwln) else echo(call :@fwrite
  ) else if "!wl%dp%!"=="1" (
    echo(echo(!@B!OUT!@B!
    echo(set "OUT="
  )
  set "wb%dp%="
  set /a dp-=1
  exit /b 0
)

rem wreal: format the popped real operand (with :w:d) into @w
:wreal
set /a dp+=1
(
  set "USE_REAL=1"
  set "wr%dp%=!xv!"
  set "wn%dp%=0"
  set "wd%dp%=-1"
  if "!tk!!tv!"=="O:" (
    %ADV%
    call :expr
    %POP%
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    set "wn%dp%=!xv!"
    if "!tk!!tv!"=="O:" (
      %ADV%
      call :expr
      %POP%
      if not "!xq!"=="c" if not "!xq!"=="s" call :mat
      set "wd%dp%=!xv!"
    )
  )
  echo(set "@ra=!wr%dp%!"
  echo(set /a "@wn=!wn%dp%!, @wd=!wd%dp%!"
  echo(call :@rfmt
  set /a dp-=1
  exit /b 0
)

rem b_read LN: read/readln from the console or from a text file
:b_read
set /a dp+=1
(
  set "rl%dp%=%1"
  set "rb%dp%="
  set "rf%dp%="
  set "rg%dp%=if not defined @INL (call :@rdln !@A! set "OUT=" !@A! set "@INL=1"!@R!"
  set "rt%dp%=RDTOK"
  %ADV%
  if "!tk!!tv!"=="O(" (
    %ADV%
    if /i "!tk!!tv!"=="Iinput" (
      %ADV%
      if "!tk!!tv!"=="O," %ADV%
    )
    call :isfile
    if "!isf!"=="1" (
      call :desig
      call :fsel
      for %%C in (!dt!) do if "!TFB%%C!"=="1" set "rb%dp%=!TEL%%C!"
      set "rf%dp%=!fsx!"
      echo(set "@CI=!@B!@IN!@B!"
      echo(set "@CL=!@B!@INL!@B!"
      echo(!fsx!
      echo(call :@fload
      set "rg%dp%=if not defined @INL call :@fnext"
      set "rt%dp%=RDTOKF"
      if "!tk!!tv!"=="O," %ADV%
    )
    if defined rb%dp% (
      set "USE_BFILE=1"
      set "bet=!rb%dp%!"
      call :b_bio R
      set "rl%dp%=0"
    )
    for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" (
      call :desig
      for %%C in (!dt!) do (
        set "rc%dp%=!TC%%C!"
        set "ro%dp%=!TO%%C!"
      )
      if defined rf%dp% echo(!rf%dp%!
      echo(!rg%dp%!
      if "!rc%dp%!"=="A" (
        call :isca !dt!
        if "!ica!"=="1" set "rc%dp%=S"
      )
      if "!rc%dp%!"=="S" (
        set "xv=!@B!@IN!@B!"
        set "xt=4"
        set "xq=s"
        set "xn=@IN"
        %PUSH%
        call :assign
        echo(set "@IN="
      ) else if "!rc%dp%!"=="R" (
        set "USE_REAL=1"
        call :copylib !rt%dp%!
        echo(set "@w=!@B!@IT!@B!"
        echo(call :@rparse
        set "xv=!@B!@rr!@B!"
        set "xt=5"
        set "xq=s"
        set "xn=@rr"
        %PUSH%
        call :assign
      ) else if "!ro%dp%!"=="C" (
        echo(if defined @IN (set "@ch=!@B!@IN:~0,1!@B!" !@A! set "@IN=!@B!@IN:~1!@B!"!@R! else (set "@ch= " !@A! set "@INL="!@R!
        call :copylib ORD
        set "xv=@rd"
        set "xt=3"
        set "xq=s"
        set "xn=@rd"
        %PUSH%
        call :assign
      ) else (
        call :copylib !rt%dp%!
        set "xv=@IT"
        set "xt=1"
        set "xq=s"
        set "xn=@IT"
        %PUSH%
        call :assign
      )
      if "!tk!!tv!"=="O," %ADV%
    )
    %ADV%
  )
  if "!rl%dp%!"=="1" (
    if defined rf%dp% (
      echo(!rf%dp%!
      echo(if not defined @INL call :@fnext
    ) else echo(if not defined @INL (call :@rdln !@A! set "OUT="!@R!
    echo(set "@INL="
  )
  if defined rf%dp% (
    echo(!rf%dp%!
    echo(call :@fsave
    echo(set "@IN=!@B!@CI!@B!"
    echo(set "@INL=!@B!@CL!@B!"
  )
  set /a dp-=1
  exit /b 0
)

rem b_incdec OP: inc(x[, n]) / dec(x[, n])
:b_incdec
set /a dp+=1
(
  set "io%dp%=%1"
  %ADV%
  %ADV%
  call :desig
  set "id%dp%=!dn!"
  set "idd%dp%=!dd!"
  set "it%dp%=!dt!"
  set "nv%dp%=1"
  if "!tk!!tv!"=="O," (
    %ADV%
    call :expr
    %POP%
    set "nv%dp%=!xv!"
  )
  %ADV%
  if "!idd%dp%!"=="0" (echo(set /a "!id%dp%!!io%dp%!=!nv%dp%!") else echo(for !@P!!@P!# in (!@B!!id%dp%!!@B!^) do set /a "!@P!!@P!#!io%dp%!=!nv%dp%!"
  for %%C in (!it%dp%!) do if defined TW%%C (
    set "dn=!id%dp%!"
    set "dd=!idd%dp%!"
    call :wrap16
  )
  set /a dp-=1
  exit /b 0
)

rem b_incl 0|1: include(s, x) / exclude(s, x)
:b_incl
set /a dp+=1
(
  set "ie%dp%=%1"
  %ADV%
  %ADV%
  call :desig
  if "!dd!"=="1" (
    %TMP%
    echo(for !@P!!@P!# in (!@B!!dn!!@B!^) do set "!tn!=!@P!!@P!#"
    set "dn=!tn!"
  )
  set "is%dp%=!dn!"
  set "id%dp%=!dd!"
  %ADV%
  call :expr
  %POP%
  %IFOP%
  %ADV%
  if "!id%dp%!"=="0" (
    if "!ie%dp%!"=="0" (
      echo(for !@P!!@P!# in (!io!^) do if "!@B!!is%dp%!: !@P!!@P!# =!@B!"=="!@B!!is%dp%!!@B!" set "!is%dp%!=!@B!!is%dp%!!@B!!@P!!@P!# "
    ) else echo(for !@P!!@P!# in (!io!^) do set "!is%dp%!=!@B!!is%dp%!: !@P!!@P!# = !@B!"
  ) else (
    if "!ie%dp%!"=="0" (
      echo(for /f "tokens=1,2" !@P!!@P!a in ("!@B!!is%dp%!!@B! !io!"^) do for /f "delims=" !@P!!@P!c in ("!@B!!@P!!@P!a!@B!"^) do if "!@B!!@P!!@P!a: !@P!!@P!b =!@B!"=="!@P!!@P!c" set "!@P!!@P!a=!@P!!@P!c!@P!!@P!b "
    ) else echo(for /f "tokens=1,2" !@P!!@P!a in ("!@B!!is%dp%!!@B! !io!"^) do set "!@P!!@P!a=!@B!!@P!!@P!a: !@P!!@P!b = !@B!"
  )
  set /a dp-=1
  exit /b 0
)

rem fsel: after desig of a file variable, the text that selects it -> fsx
:fsel
(
  set "USE_FILE=1"
  if "!dd!"=="0" (set "fsx=set "@F=!dn!"") else set "fsx=set "@F=!@B!!dn!!@B!""
  exit /b 0
)

rem isfile: is the current token a file variable followed by ',' or ')'? -> isf=1
:isfile
(
  set "isf=0"
  if "!tk!"=="I" (
    set "lkn=!tv!" & %LOOKUP%
    if defined fs for %%S in (!fs!) do for %%C in (!YT%%S!) do if "!TC%%C!"=="F" set "isf=1"
    set /a tq=tp+1
    for %%Q in (!tq!) do set "nx=!TK%%Q!!TV%%Q!"
    if not "!nx!"=="O," if not "!nx!"=="O)" set "isf=0"
  )
  exit /b 0
)

rem fbufop peek|get: the buffer variable of a text file (ISO f^ / get).
rem The file: fbn (name), fbd (dynamic), fbs (I = standard input).
:fbufop
(
  if "!fbs!"=="I" (
    set "USE_SEOF=1"
    echo(call :@seof
  ) else (
    set "USE_FILE=1"
    echo(set "@CI=!@B!@IN!@B!"
    echo(set "@CL=!@B!@INL!@B!"
    if "!fbd!"=="0" (echo(set "@F=!fbn!") else echo(set "@F=!@B!!fbn!!@B!"
    echo(call :@fload
    echo(if not defined @INL call :@fnext
  )
  if "%1"=="peek" (echo(if defined @IN (set "@ch=!@B!@IN:~0,1!@B!"!@R! else set "@ch= ") else echo(if defined @IN (set "@IN=!@B!@IN:~1!@B!"!@R! else set "@INL="
  if not "!fbs!"=="I" (
    if "!fbd!"=="0" (echo(set "@F=!fbn!") else echo(set "@F=!@B!!fbn!!@B!"
    echo(call :@fsave
    echo(set "@IN=!@B!@CI!@B!"
    echo(set "@INL=!@B!@CL!@B!"
  )
  exit /b 0
)

rem b_block R|W: blockread/blockwrite(f, buf, count[, result]) on untyped files;
rem buf is an array of one-byte elements (byte, char, boolean)
:b_block
set /a dp+=1
(
  set "USE_BFILE=1"
  %ADV%
  %ADV%
  call :desig
  call :fsel
  set "kf%dp%=!fsx!"
  %ADV%
  call :desig
  if "!dd!"=="0" (set "kb%dp%=!dn!") else set "kb%dp%=!@B!!dn!!@B!"
  %ADV%
  call :expr
  %POP%
  if not "!xq!"=="c" if not "!xq!"=="s" call :mat
  if "!xq!"=="c" (set "kc%dp%=!xv!") else set "kc%dp%=!xn!"
  echo(!kf%dp%!
  echo(set /a "@bk=!kc%dp%!"
  if "%1"=="R" (
    echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "@bo=!@P!!@P!f#p*!@P!!@P!f#z, @br=(!@P!!@P!f#n-@bo)/!@P!!@P!f#z"
    echo(if !@B!@br!@B! GTR !@B!@bk!@B! set "@br=!@B!@bk!@B!"
    echo(if !@B!@br!@B! LSS 0 set "@br=0"
  ) else (
    echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "@bo=!@P!!@P!f#p*!@P!!@P!f#z, @br=@bk"
  )
  echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "@bn=@br*!@P!!@P!f#z-1"
  if "%1"=="R" (
    echo(for /f "tokens=1,2" !@P!!@P!u in ("!@B!@F!@B! !kb%dp%!"^) do for /l !@P!!@P!y in (0,1,!@B!@bn!@B!^) do (set /a "@bx=@bo+!@P!!@P!y" !@A! for !@P!!@P!x in (!@B!@bx!@B!^) do set /a "!@P!!@P!v_!@P!!@P!y=!@P!!@P!u_!@P!!@P!x"!@R!
    echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "!@P!!@P!f#p+=@br"
  ) else (
    echo(for /f "tokens=1,2" !@P!!@P!u in ("!@B!@F!@B! !kb%dp%!"^) do for /l !@P!!@P!y in (0,1,!@B!@bn!@B!^) do (set /a "@bx=@bo+!@P!!@P!y" !@A! for !@P!!@P!x in (!@B!@bx!@B!^) do set /a "!@P!!@P!u_!@P!!@P!x=!@P!!@P!v_!@P!!@P!y"!@R!
    echo(for !@P!!@P!f in (!@B!@F!@B!^) do (set /a "!@P!!@P!f#p+=@br, @bx=@bo+@bn+1" !@A! set "!@P!!@P!f#w=1" !@A! if !@B!@bx!@B! GTR !@B!!@P!!@P!f#n!@B! set "!@P!!@P!f#n=!@B!@bx!@B!"!@R!
  )
  if "!tk!!tv!"=="O," (
    %ADV%
    call :desig
    set "xv=@br" & set "xt=1" & set "xq=s" & set "xn=@br"
    %PUSH%
    call :assign
  )
  %ADV%
  set /a dp-=1
  exit /b 0
)

rem b_pack 0|1: pack(a, i, z) copies a[i..] into z; unpack(z, a, i) copies z into a[i..]
:b_pack
set /a dp+=1
(
  %ADV%
  %ADV%
  call :desig
  if "!dd!"=="0" (set "pa%dp%=!dn!") else set "pa%dp%=!@B!!dn!!@B!"
  set "pt%dp%=!dt!"
  %ADV%
  if "%1"=="0" (
    call :expr
    %POP%
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    set "pi%dp%=!xv!"
    %ADV%
    call :desig
    if "!dd!"=="0" (set "pz%dp%=!dn!") else set "pz%dp%=!@B!!dn!!@B!"
    set "py%dp%=!dt!"
    set "pu%dp%=!pa%dp%!"
    set "pv%dp%=!pt%dp%!"
  ) else (
    set "pz%dp%=!pa%dp%!"
    set "py%dp%=!pt%dp%!"
    call :desig
    if "!dd!"=="0" (set "pu%dp%=!dn!") else set "pu%dp%=!@B!!dn!!@B!"
    set "pv%dp%=!dt!"
    %ADV%
    call :expr
    %POP%
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    set "pi%dp%=!xv!"
  )
  %ADV%
  for %%Z in (!py%dp%!) do set /a "pn%dp%=THI%%Z-TLO%%Z"
  for %%U in (!pv%dp%!) do set "pl%dp%=!TLO%%U!"
  echo(set /a "@pi=!pi%dp%!-!pl%dp%!"
  if "%1"=="0" (
    echo(for /f "tokens=1,2" !@P!!@P!u in ("!pu%dp%! !pz%dp%!"^) do for /l !@P!!@P!y in (0,1,!pn%dp%!^) do (set /a "@pk=@pi+!@P!!@P!y" !@A! for !@P!!@P!x in (!@B!@pk!@B!^) do set "!@P!!@P!v_!@P!!@P!y=!@B!!@P!!@P!u_!@P!!@P!x!@B!"!@R!
  ) else (
    echo(for /f "tokens=1,2" !@P!!@P!u in ("!pu%dp%! !pz%dp%!"^) do for /l !@P!!@P!y in (0,1,!pn%dp%!^) do (set /a "@pk=@pi+!@P!!@P!y" !@A! for !@P!!@P!x in (!@B!@pk!@B!^) do set "!@P!!@P!u_!@P!!@P!x=!@B!!@P!!@P!v_!@P!!@P!y!@B!"!@R!
  )
  set /a dp-=1
  exit /b 0
)

rem b_getput get|put|page
:b_getput
(
  %ADV%
  set "fbs=O"
  set "fbn="
  if "!tk!!tv!"=="O(" (
    %ADV%
    call :desig
    set "fbn=!dn!"
    set "fbd=!dd!"
    set "fbs=!dstd!"
    %ADV%
  )
  if "%1"=="get" call :fbufop get
  if "%1"=="put" (
    if "!fbs!"=="O" (
      echo(for !@P!!@P!# in (!@B!@PB!@B!^) do set "OUT=!@B!OUT!@B!!@B!@C!@P!!@P!#:~1!@B!"
    ) else (
      set "USE_FILE=1"
      if "!fbd!"=="0" (echo(set "@F=!fbn!") else echo(set "@F=!@B!!fbn!!@B!"
      echo(for !@P!!@P!# in (!@B!@PB!@B!^) do set "@FB=!@B!@C!@P!!@P!#:~1!@B!"
      echo(call :@fwrite
    )
  )
  exit /b 0
)

rem b_file NAME: assign/reset/rewrite/append/close/erase/flush
:b_file
set /a dp+=1
(
  set "bf%dp%=%1"
  %ADV%
  %ADV%
  call :desig
  call :fsel
  echo(!fsx!
  set "fb%dp%="
  for %%C in (!dt!) do if "!TFB%%C!"=="1" (
    set "fb%dp%=!TEL%%C!"
    set "USE_BFILE=1"
  )
  if /i "!bf%dp%!"=="assign" (
    %ADV%
    call :expr
    %POP%
    call :convert 4
    echo(set "@w=!xv!"
    echo(call :@fassign
  ) else if defined fb%dp% (
    if /i "!bf%dp%!"=="reset" echo(call :@breset
    if /i "!bf%dp%!"=="rewrite" echo(call :@brewrite
    set "fz%dp%=1"
    for %%C in (!dt!) do if defined TUT%%C set "fz%dp%=128"
    for %%W in (reset rewrite) do if /i "!bf%dp%!"=="%%W" (
      if "!tk!!tv!"=="O," (
        %ADV%
        call :expr
        %POP%
        set "fz%dp%=!xv!"
      )
      echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "!@P!!@P!f#z=!fz%dp%!"
    )
    if /i "!bf%dp%!"=="close" echo(call :@bclose
    if /i "!bf%dp%!"=="erase" echo(call :@ferase
    if /i "!bf%dp%!"=="seek" (
      %ADV%
      call :expr
      %POP%
      echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "!@P!!@P!f#p=!xv!"
    )
  ) else if /i "!bf%dp%!"=="reset" (
    echo(call :@freset
  ) else if /i "!bf%dp%!"=="rewrite" (
    echo(call :@frewrite
  ) else if /i "!bf%dp%!"=="append" (
    echo(call :@fappend
  ) else if /i "!bf%dp%!"=="close" (
    echo(call :@fclose
  ) else if /i "!bf%dp%!"=="erase" (
    echo(call :@ferase
  )
  for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" %ADV%
  %ADV%
  set /a dp-=1
  exit /b 0
)

rem b_eof NAME: eof / eoln, with or without a file argument -> pushes boolean
:b_eof
set /a dp+=1
(
  set "be%dp%=%1"
  set "bx%dp%="
  if "!tk!!tv!"=="O(" (
    %ADV%
    call :isfile
    if "!isf!"=="1" (
      call :desig
      call :fsel
      set "bx%dp%=!fsx!"
      if "!dstd!"=="I" set "bx%dp%="
      set "by%dp%="
      for %%C in (!dt!) do if "!TFB%%C!"=="1" (
        call :tsize !TEL%%C!
        set "by%dp%=!tsz!"
      )
      for %%C in (!dt!) do if defined TUT%%C set "by%dp%=!@P!!@P!f#z"
    ) else (
      %ADV%
    )
    %ADV%
  )
  %TMP%
  if defined bx%dp% (
    echo(!bx%dp%!
    if defined by%dp% (
      if /i "!be%dp%!"=="filesize" (echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "!tn!=!@P!!@P!f#n/!by%dp%!") else if /i "!be%dp%!"=="filepos" (echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "!tn!=!@P!!@P!f#p") else (
        echo(set "!tn!=0"
        echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "@bv=!@P!!@P!f#p*!by%dp%!"
        echo(for !@P!!@P!f in (!@B!@F!@B!^) do if !@B!@bv!@B! GEQ !@B!!@P!!@P!f#n!@B! set "!tn!=1"
      )
    ) else     if /i "!be%dp%!"=="eof" (
      echo(call :@feof
      echo(set "!tn!=!@B!@fe!@B!"
    ) else (
      echo(set "@CI=!@B!@IN!@B!"
      echo(set "@CL=!@B!@INL!@B!"
      echo(!bx%dp%!
      echo(call :@fload
      echo(if not defined @INL call :@fnext
      echo(set "!tn!=0"
      echo(if "!@B!@IN!@B!"=="" set "!tn!=1"
      echo(!bx%dp%!
      echo(call :@fsave
      echo(set "@IN=!@B!@CI!@B!"
      echo(set "@INL=!@B!@CL!@B!"
    )
  ) else (
    if /i "!be%dp%!"=="eof" (
      set "USE_SEOF=1"
      echo(call :@seof
      echo(set "!tn!=!@B!@fe!@B!"
    ) else (
      set "USE_SEOF=1"
      echo(call :@seof
      echo(set "!tn!=0"
      echo(if "!@B!@IN!@B!"=="" set "!tn!=1"
    )
  )
  set "xv=!tn!" & set "xt=2" & set "xq=s" & set "xn=!tn!"
  if /i "!be%dp%!"=="filesize" set "xt=1"
  if /i "!be%dp%!"=="filepos" set "xt=1"
  %PUSH%
  set /a dp-=1
  exit /b 0
)

rem tsize TYPE -> tsz (bytes of a typed-file element)
:tsize
set /a dp+=1
(
  set "zc%dp%=!TC%1!"
  set "tsz=!TSZ%1!"
  if not defined tsz (
    if "!zc%dp%!"=="A" (
      set /a "zn%dp%=THI%1-TLO%1+1"
      call :tsize !TEL%1!
      set /a "tsz*=zn%dp%"
    ) else if "!zc%dp%!"=="C" (
      set "zs%dp%=0"
      for %%F in (!TFL%1!) do (
        call :tsize !TF%1_%%F!
        set /a "zs%dp%+=tsz"
      )
      set "tsz=!zs%dp%!"
    ) else (
      set "tsz=4"
      if !TLO%1! GEQ 0 if !THI%1! LEQ 255 set "tsz=1"
    )
  )
  set "tz%dp%=!tsz!"
  set /a dp-=1
  set "tsz=!tz%dp%!"
  exit /b 0
)

rem bser TYPE DEPTH MODE: (de)serialize the value named bsn<DEPTH> at @bo
:bser
set /a dp+=1
(
  set "bq%dp%=%2"
  set "bc%dp%=!TC%1!"
  if "!bc%dp%!"=="A" (
    set /a "bm%dp%=THI%1-TLO%1, bj%dp%=%2+1"
    set "bl%dp%=hijklmno"
    for %%K in (%2) do set "bl%dp%=!bl%dp%:~%%K,1!"
    echo(for /l !@P!!@P!!bl%dp%! in (0,1,!bm%dp%!^) do (
    for %%J in (!bj%dp%!) do (
      set "bsn%%J=!bsn%2!_!@P!!@P!!bl%dp%!"
      call :bser !TEL%1! %%J %3
    )
    echo(!@R!
  ) else if "!bc%dp%!"=="C" (
    set /a "bj%dp%=%2+1"
    for %%F in (!TFL%1!) do for %%J in (!bj%dp%!) do (
      set "bsn%%J=!bsn%2!_%%F"
      call :bser !TF%1_%%F! %%J %3
    )
  ) else if "!bc%dp%!"=="S" (
    if "%3"=="W" (
      echo(set "@bs=!@B!!bsn%2!!@B!"
      echo(call :@bwstr
    ) else (
      echo(call :@brstr
      echo(set "!bsn%2!=!@B!@bs!@B!"
    )
  ) else if "!bc%dp%!"=="R" (
    if "%3"=="W" (
      echo(set "@bs=!@B!!bsn%2!!@B!"
      echo(call :@bwreal
    ) else (
      echo(call :@brreal
      echo(set "!bsn%2!=!@B!@bs!@B!"
    )
  ) else (
    call :tsize %1
    set /a "bz%dp%=tsz-1"
    if "%3"=="R" echo(set "@bv=0"
    for /l %%K in (0,1,!bz%dp%!) do (
      set /a "bs%dp%=%%K*8"
      if "%3"=="W" (
        echo(for /f "tokens=1,2" !@P!!@P!f in ("!@B!@F!@B! !@B!@bo!@B!"^) do set /a "!@P!!@P!f_!@P!!@P!g=(!bsn%2!!@G!!@G!!bs%dp%!)!@A!255, @bo+=1"
      ) else (
        echo(for /f "tokens=1,2" !@P!!@P!f in ("!@B!@F!@B! !@B!@bo!@B!"^) do set /a "@bv!@V!=!@P!!@P!f_!@P!!@P!g!@L!!@L!!bs%dp%!, @bo+=1"
      )
    )
    if "%3"=="R" (
      if "!TSG%1!"=="1" if "!tsz!"=="1" echo(if !@B!@bv!@B! GEQ 128 set /a "@bv-=256"
      if "!TSG%1!"=="1" if "!tsz!"=="2" echo(if !@B!@bv!@B! GEQ 32768 set /a "@bv-=65536"
      echo(set /a "!bsn%2!=@bv"
    )
  )
  set /a dp-=1
  exit /b 0
)

rem b_bio W|R: write/read for a typed (binary) file; file selected by fsx, element type bet
:b_bio
set /a dp+=1
(
  set "bw%dp%=%1"
  set "bt%dp%=!bet!"
  set "bf%dp%=!fsx!"
  call :tsize !bet!
  set "bz%dp%=!tsz!"
  for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" for /l %%_ in (1,1,8) do if not "!tk!!tv!"=="O)" (
    %TMP%
    set "bn%dp%=!tn!"
    for %%C in (!bt%dp%!) do set "bk%dp%=!TC%%C!"
    if "!bw%dp%!"=="W" (
      call :expr
      %POP%
      if "!bk%dp%!"=="A" (
        if "!xq!"=="d" (set "ecs=!@B!!xv!!@B!") else set "ecs=!xv!"
        set "ecd=!bn%dp%!"
        set "ect=!bt%dp%!"
        call :emitcopy
      ) else if "!bk%dp%!"=="C" (
        if "!xq!"=="d" (set "ecs=!@B!!xv!!@B!") else set "ecs=!xv!"
        set "ecd=!bn%dp%!"
        set "ect=!bt%dp%!"
        call :emitcopy
      ) else (
        call :convert !bt%dp%!
        if "!bk%dp%!"=="O" (echo(set /a "!bn%dp%!=!xv!") else echo(set "!bn%dp%!=!xv!"
      )
    ) else (
      call :desig
      set "rn%dp%=!dn!"
      set "rd%dp%=!dd!"
      set "rt%dp%=!dt!"
      set "rk%dp%=!dk!"
    )
    echo(!bf%dp%!
    echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "@bo=!@P!!@P!f#p*!bz%dp%!"
    set "bsn1=!bn%dp%!"
    call :bser !bt%dp%! 1 !bw%dp%!
    if "!bw%dp%!"=="W" (
      echo(for !@P!!@P!f in (!@B!@F!@B!^) do (set /a "!@P!!@P!f#p+=1" !@A! set "!@P!!@P!f#w=1" !@A! if !@B!@bo!@B! GTR !@B!!@P!!@P!f#n!@B! set "!@P!!@P!f#n=!@B!@bo!@B!"!@R!
    ) else (
      echo(for !@P!!@P!f in (!@B!@F!@B!^) do set /a "!@P!!@P!f#p+=1"
      set "dn=!rn%dp%!"
      set "dd=!rd%dp%!"
      set "dt=!rt%dp%!"
      set "dk=!rk%dp%!"
      if "!bk%dp%!"=="A" (
        if "!dd!"=="0" (set "ecd=!dn!") else set "ecd=!@B!!dn!!@B!"
        set "ecs=!bn%dp%!"
        set "ect=!bt%dp%!"
        call :emitcopy
      ) else if "!bk%dp%!"=="C" (
        if "!dd!"=="0" (set "ecd=!dn!") else set "ecd=!@B!!dn!!@B!"
        set "ecs=!bn%dp%!"
        set "ect=!bt%dp%!"
        call :emitcopy
      ) else (
        set "xn=!bn%dp%!"
        set "xt=!bt%dp%!"
        set "xq=s"
        if "!bk%dp%!"=="O" (set "xv=!bn%dp%!") else set "xv=!@B!!bn%dp%!!@B!"
        %PUSH%
        call :assign
      )
    )
    if "!tk!!tv!"=="O," %ADV%
  )
  set /a dp-=1
  exit /b 0
)

rem b_color 0|1: textcolor / textbackground through ANSI escape sequences
:b_color
(
  set "USE_CRT=1"
  %ADV%
  %ADV%
  call :expr
  %POP%
  if not "!xq!"=="c" if not "!xq!"=="s" call :mat
  if "!xq!"=="c" (set "cv_=!xv!") else set "cv_=!@B!!xn!!@B!"
  %ADV%
  echo(if not defined @ESC call :@crtinit
  if "%1"=="0" (
    echo(for /f !@P!!@P!# in ('set /a "!cv_!&15"'^) do set /a "@cc=@CM!@P!!@P!#"
  ) else echo(for /f !@P!!@P!# in ('set /a "!cv_!&7"'^) do set /a "@cc=@CM!@P!!@P!#+10"
  echo(set "OUT=!@B!OUT!@B!!@B!@ESC!@B![!@B!@cc!@B!m"
  exit /b 0
)

rem str(x[:w], s)
:b_str
set /a dp+=1
(
  %ADV%
  %ADV%
  call :expr
  %POP%
  set "sr%dp%=0"
  for %%C in (!xt!) do if "!TC%%C!"=="R" set "sr%dp%=1"
  if "!sr%dp%!"=="1" (call :wreal) else (
  if not "!xq!"=="c" if not "!xq!"=="s" call :mat
  if "!xq!"=="c" (set "sv%dp%=!xv!") else set "sv%dp%=!@B!!xn!!@B!"
  echo(set "@w=!sv%dp%!"
  if "!tk!!tv!"=="O:" (
    %ADV%
    call :expr
    %POP%
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    set "USE_PAD=1"
    echo(set /a "@wn=!xv!"
    echo(call :@pad
  )
  )
  %ADV%
  call :desig
  set "xv=!@B!@w!@B!"
  set "xt=4"
  set "xq=s"
  set "xn=@w"
  %PUSH%
  call :assign
  %ADV%
  set /a dp-=1
  exit /b 0
)

rem val(s, v, code)
:b_val
set /a dp+=1
(
  %ADV%
  %ADV%
  call :expr
  %POP%
  echo(set "@w=!xv!"
  %ADV%
  call :desig
  set "xv=@w"
  set "xt=1"
  set "xq=e"
  set "xn="
  for %%C in (!dt!) do if "!TC%%C!"=="R" (
    set "USE_REAL=1"
    echo(call :@rparse
    set "xv=!@B!@rr!@B!"
    set "xt=5"
    set "xq=s"
    set "xn=@rr"
  )
  %PUSH%
  call :assign
  if "!tk!!tv!"=="O," (
    %ADV%
    call :desig
    set "xv=0"
    set "xt=1"
    set "xq=c"
    %PUSH%
    call :assign
  )
  %ADV%
  set /a dp-=1
  exit /b 0
)

rem delete(s, i, n)
:b_delete
set /a dp+=1
(
  %ADV%
  %ADV%
  call :desig
  set "dn%dp%=!dn!"
  set "dd%dp%=!dd!"
  set "dt%dp%=!dt!"
  %ADV%
  call :expr
  %POP%
  set "di%dp%=!xv!"
  %ADV%
  call :expr
  %POP%
  echo(set /a "@i=!di%dp%!-1, @k=!di%dp%!+!xv!"
  echo(if !@B!@i!@B! LSS 0 set "@i=0"
  %ADV%
  if "!dd%dp%!"=="0" (
    echo(set "@sq=.!@B!!dn%dp%!!@B!"
    echo(for /f "tokens=1,2" !@P!!@P!a in ("!@B!@i!@B! !@B!@k!@B!"^) do set "!dn%dp%!=!@B!@sq:~1,!@P!!@P!a!@B!!@B!@sq:~!@P!!@P!b!@B!"
  ) else (
    echo(for !@P!!@P!# in (!@B!!dn%dp%!!@B!^) do set "@sq=.!@B!!@P!!@P!#!@B!"
    echo(for /f "tokens=1-3" !@P!!@P!a in ("!@B!!dn%dp%!!@B! !@B!@i!@B! !@B!@k!@B!"^) do set "!@P!!@P!a=!@B!@sq:~1,!@P!!@P!b!@B!!@B!@sq:~!@P!!@P!c!@B!"
  )
  set /a dp-=1
  exit /b 0
)

rem insert(src, s, i)
:b_insert
set /a dp+=1
(
  %ADV%
  %ADV%
  call :expr
  %POP%
  call :convert 4
  echo(set "@w=!xv!"
  %ADV%
  call :desig
  set "dn%dp%=!dn!"
  set "dd%dp%=!dd!"
  %ADV%
  call :expr
  %POP%
  echo(set /a "@i=!xv!-1, @k=!xv!"
  echo(if !@B!@i!@B! LSS 0 set /a "@i=0, @k=1"
  %ADV%
  if "!dd%dp%!"=="0" (
    echo(set "@sq=.!@B!!dn%dp%!!@B!"
    echo(for /f "tokens=1,2" !@P!!@P!a in ("!@B!@i!@B! !@B!@k!@B!"^) do set "!dn%dp%!=!@B!@sq:~1,!@P!!@P!a!@B!!@B!@w!@B!!@B!@sq:~!@P!!@P!b!@B!"
  ) else (
    echo(for !@P!!@P!# in (!@B!!dn%dp%!!@B!^) do set "@sq=.!@B!!@P!!@P!#!@B!"
    echo(for /f "tokens=1-3" !@P!!@P!a in ("!@B!!dn%dp%!!@B! !@B!@i!@B! !@B!@k!@B!"^) do set "!@P!!@P!a=!@B!@sq:~1,!@P!!@P!b!@B!!@B!@w!@B!!@B!@sq:~!@P!!@P!c!@B!"
  )
  set /a dp-=1
  exit /b 0
)

rem rfunc ROUTINE: real function of the popped argument
:rfunc
(
  set "USE_MATH=1"
  %POP%
  call :toreal
  echo(set "@ra=!xv!"
  echo(call :%1
  %TMP%
  echo(set "!tn!=!@B!@rr!@B!"
  set "xv=!@B!!tn!!@B!" & set "xt=5" & set "xq=s" & set "xn=!tn!"
  %PUSH%
  exit /b 0
)

rem b_power: power(x, y) = exp(y * ln(x)), exact loop for integer y
:b_power
set /a dp+=1
(
  set "USE_MATH=1"
  %POP%
  call :toreal
  set "pa%dp%=!xv!"
  %ADV%
  call :expr
  %POP%
  for %%C in (!xt!) do set "pc%dp%=!TC%%C!"
  if "!pc%dp%!"=="O" (
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    if "!xq!"=="c" (set "pe%dp%=!xv!") else set "pe%dp%=!@B!!xn!!@B!"
    %TMP%
    set "pr%dp%=!tn!"
    echo(set "!tn!=10000000:-7"
    echo(set /a "@yp=!pe%dp%!"
    echo(set "@yb=!pa%dp%!"
    echo(if !@B!@yp!@B! LSS 0 (set "@ra=10000000:-7" !@A! set "@rb=!@B!@yb!@B!" !@A! call :@rdiv !@A! set "@yb=!@B!@rr!@B!" !@A! set /a "@yp=-@yp"!@R!
    echo(for /l !@P!!@P!_ in (1,1,!@B!@yp!@B!^) do (set "@ra=!@B!!tn!!@B!" !@A! set "@rb=!@B!@yb!@B!" !@A! call :@rmul !@A! set "!tn!=!@B!@rr!@B!"!@R!
  ) else (
    call :toreal
    echo(set "@ra=!pa%dp%!"
    echo(call :@rln
    echo(set "@ra=!@B!@rr!@B!"
    echo(set "@rb=!xv!"
    echo(call :@rmul
    echo(set "@ra=!@B!@rr!@B!"
    echo(call :@rexp
    %TMP%
    set "pr%dp%=!tn!"
    echo(set "!tn!=!@B!@rr!@B!"
  )
  set "xv=!@B!!pr%dp%!!@B!" & set "xt=5" & set "xq=s" & set "xn=!pr%dp%!"
  %PUSH%
  set /a dp-=1
  exit /b 0
)

rem b_minmax GTR|LSS: max/min of two values
:b_minmax
set /a dp+=1
(
  set "mo%dp%=%1"
  %POP%
  set "ma%dp%=!xv!"
  set "mq%dp%=!xq!"
  set "mt%dp%=!xt!"
  set "mn%dp%=!xn!"
  %ADV%
  call :expr
  %POP%
  set "mr%dp%=0"
  for %%C in (!xt! !mt%dp%!) do if "!TC%%C!"=="R" set "mr%dp%=1"
  if "!mr%dp%!"=="1" (
    call :toreal
    set "mb%dp%=!xv!"
    set "xv=!ma%dp%!" & set "xq=!mq%dp%!" & set "xt=!mt%dp%!" & set "xn=!mn%dp%!"
    call :toreal
    %TMP%
    echo(set "!tn!=!xv!"
    echo(set "@ra=!xv!"
    echo(set "@rb=!mb%dp%!"
    echo(call :@rcmp
    if "!mo%dp%!"=="GTR" (echo(if !@B!@sc!@B! LSS 0 set "!tn!=!mb%dp%!") else echo(if !@B!@sc!@B! GTR 0 set "!tn!=!mb%dp%!"
    set "xv=!@B!!tn!!@B!" & set "xt=5" & set "xq=s" & set "xn=!tn!"
  ) else (
    %IFOP%
    set "mb%dp%=!io!"
    set "xv=!ma%dp%!" & set "xq=!mq%dp%!" & set "xt=!mt%dp%!" & set "xn=!mn%dp%!"
    %IFOP%
    %TMP%
    echo(set "!tn!=!io!"
    echo(if !mb%dp%! !mo%dp%! !io! set "!tn!=!mb%dp%!"
    set "xv=!tn!" & set "xt=1" & set "xq=s" & set "xn=!tn!"
  )
  %PUSH%
  set /a dp-=1
  exit /b 0
)

rem b_case 0|1: uppercase/lowercase of a string or a char
:b_case
(
  %POP%
  for %%C in (!xt!) do set "bc_=!TC%%C!"
  if "!bc_!"=="O" (
    if not "!xq!"=="c" if not "!xq!"=="s" call :mat
    %TMP%
    echo(set /a "!tn!=!xv!"
    if "%1"=="0" (echo(if !@B!!tn!!@B! GEQ 97 if !@B!!tn!!@B! LEQ 122 set /a "!tn!-=32") else echo(if !@B!!tn!!@B! GEQ 65 if !@B!!tn!!@B! LEQ 90 set /a "!tn!+=32"
    set "xv=!tn!" & set "xt=3" & set "xq=s" & set "xn=!tn!"
  ) else (
    %TMP%
    echo(set "!tn!=!xv!"
    if "%1"=="0" (
      echo(if defined !tn! for !@P!!@P!# in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z^) do set "!tn!=!@B!!tn!:!@P!!@P!#=!@P!!@P!#!@B!"
    ) else echo(if defined !tn! for !@P!!@P!# in (a b c d e f g h i j k l m n o p q r s t u v w x y z^) do set "!tn!=!@B!!tn!:!@P!!@P!#=!@P!!@P!#!@B!"
    set "xv=!@B!!tn!!@B!" & set "xt=4" & set "xq=s" & set "xn=!tn!"
  )
  %PUSH%
  exit /b 0
)

rem b_trim: remove leading and trailing spaces
:b_trim
(
  %POP%
  %TMP%
  echo(set "!tn!=!xv!"
  echo(for /l !@P!!@P!_ in (1,1,16^) do if "!@B!!tn!:~0,1!@B!"==" " for /l !@P!!@P!_ in (1,1,16^) do if "!@B!!tn!:~0,1!@B!"==" " set "!tn!=!@B!!tn!:~1!@B!"
  echo(for /l !@P!!@P!_ in (1,1,16^) do if "!@B!!tn!:~-1!@B!"==" " for /l !@P!!@P!_ in (1,1,16^) do if "!@B!!tn!:~-1!@B!"==" " set "!tn!=!@B!!tn!:~0,-1!@B!"
  set "xv=!@B!!tn!!@B!" & set "xt=4" & set "xq=s" & set "xn=!tn!"
  %PUSH%
  exit /b 0
)

rem lowhigh low|high: low(x)/high(x) for types, arrays, dynamic and open arrays
:lowhigh
set /a dp+=1
(
  set "lw%dp%=%1"
  %ADV%
  set "lt%dp%="
  set "lk%dp%="
  if "!tk!"=="I" (
    set "lkn=!tv!" & %LOOKUP%
    if defined fs for %%S in (!fs!) do (
      set "lk%dp%=!YK%%S!"
      set "lt%dp%=!YT%%S!"
    )
    if not defined fs (
      set "lk%dp%=T"
      for %%W in (integer longint int64 cardinal word smallint shortint byte) do if /i "!tv!"=="%%W" set "lt%dp%=1"
      if /i "!tv!"=="char" set "lt%dp%=3"
      if /i "!tv!"=="boolean" set "lt%dp%=2"
    )
  )
  if "!lk%dp%!"=="T" (
    %ADV%
    set "lx%dp%="
  ) else (
    call :desig
    set "lt%dp%=!dt!"
    set "lx%dp%=!dn!"
    set "ld%dp%=!dd!"
  )
  for %%C in (!lt%dp%!) do (
    set "lc%dp%=!TC%%C!"
    set "lo%dp%=!TLO%%C!"
    set "lh%dp%=!THI%%C!"
    set "ly%dp%=!TDY%%C!"
    set "le%dp%=!TIX%%C!"
  )
  set "xq=c"
  set "xn="
  if "!lt%dp%!"=="1" (
    set "xt=1"
    if "!lw%dp%!"=="low" (set "xv=-2147483648") else set "xv=2147483647"
  ) else if "!lt%dp%!"=="3" (
    set "xt=3"
    if "!lw%dp%!"=="low" (set "xv=0") else set "xv=255"
  ) else if "!lt%dp%!"=="2" (
    set "xt=2"
    if "!lw%dp%!"=="low" (set "xv=0") else set "xv=1"
  ) else if "!ly%dp%!"=="1" (
    set "xt=1"
    if "!lw%dp%!"=="low" (set "xv=0") else (
      %TMP%
      echo(set /a "!tn!=!lx%dp%!#n-1"
      set "xv=!tn!" & set "xq=s" & set "xn=!tn!"
    )
  ) else (
    set "xt=!lt%dp%!"
    if "!lc%dp%!"=="A" (
      set "xt=1"
      if defined le%dp% set "xt=!le%dp%!"
    )
    if "!lw%dp%!"=="low" (set "xv=!lo%dp%!") else set "xv=!lh%dp%!"
  )
  %PUSH%
  if not "!tk!!tv!"=="O)" call :err "')' expected"
  %ADV%
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem Built-in functions (expression position). Current token: the name.
rem ===========================================================================
:bfunc
set /a dp+=1
(
  set "fn%dp%=!tv!"
  set "fh%dp%=0"
  %ADV%
  if /i "!fn%dp%!"=="true" (
    set "xv=1" & set "xt=2" & set "xq=c" & set "xn=" & set "fh%dp%=1"
    %PUSH%
  ) else if /i "!fn%dp%!"=="false" (
    set "xv=0" & set "xt=2" & set "xq=c" & set "xn=" & set "fh%dp%=1"
    %PUSH%
  ) else if /i "!fn%dp%!"=="maxint" (
    set "xv=2147483647"
    if defined DIRT set "xv=32767"
    set "xt=1" & set "xq=c" & set "xn=" & set "fh%dp%=1"
    %PUSH%
  ) else if /i "!fn%dp%!"=="pi" (
    set "xv=31415927:-7" & set "xt=5" & set "xq=c" & set "xn=" & set "fh%dp%=1"
    %PUSH%
  ) else if /i "!fn%dp%!"=="maxlongint" (
    set "xv=2147483647" & set "xt=1" & set "xq=c" & set "xn=" & set "fh%dp%=1"
    %PUSH%
  )
  if "!fh%dp%!"=="0" if /i "!fn%dp%!"=="sizeof" (
    %ADV%
    set "lkn=!tv!" & %LOOKUP%
    set "sz_="
    if defined fs for %%S in (!fs!) do set "sz_=!YT%%S!"
    for %%W in (integer longint cardinal) do if /i "!tv!"=="%%W" set "sz_=1"
    if /i "!tv!"=="char" set "sz_=3"
    if /i "!tv!"=="boolean" set "sz_=2"
    if /i "!tv!"=="byte" set "sz_=8"
    if /i "!tv!"=="word" set "sz_=9"
    if /i "!tv!"=="real" set "sz_=5"
    if /i "!tv!"=="string" set "sz_=4"
    if not defined sz_ call :err "type or variable expected in sizeof"
    call :tsize !sz_!
    %ADV%
    if not "!tk!!tv!"=="O)" call :err "')' expected"
    %ADV%
    set "xv=!tsz!" & set "xt=1" & set "xq=c" & set "xn="
    %PUSH%
    set "fh%dp%=1"
  )
  if "!fh%dp%!"=="0" for %%W in (eof eoln filesize filepos) do if /i "!fn%dp%!"=="%%W" (
    call :b_eof %%W
    set "fh%dp%=1"
  )
  if "!fh%dp%!"=="0" for %%W in (low high) do if /i "!fn%dp%!"=="%%W" if "!tk!!tv!"=="O(" (
    call :lowhigh %%W
    set "fh%dp%=1"
  )
  if "!fh%dp%!"=="0" (
    if not "!tk!!tv!"=="O(" (
      if /i "!fn%dp%!"=="random" (
        set "USE_REAL=1"
        echo(call :@rrand
        %TMP%
        echo(set "!tn!=!@B!@rr!@B!"
        set "xv=!@B!!tn!!@B!" & set "xt=5" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if defined CRTC_!fn%dp%! (
        for %%W in (!fn%dp%!) do set "xv=!CRTC_%%W!"
        set "xt=1" & set "xq=c" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="paramcount" (
        %TMP%
        echo(set "!tn!=!@B!@AC!@B!"
        set "xv=!tn!" & set "xt=1" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="keypressed" (
        set "xv=0" & set "xt=2" & set "xq=c" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="wherex" (
        set "xv=1" & set "xt=1" & set "xq=c" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="wherey" (
        set "xv=1" & set "xt=1" & set "xq=c" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="readkey" (
        set "USE_CRT=1"
        %TMP%
        echo(call :@readkey
        echo(set "!tn!=!@B!@rd!@B!"
        set "xv=!tn!" & set "xt=3" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="eof" (
        %TMP%
        echo(set "!tn!=0"
        set "xv=!tn!" & set "xt=2" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else (
        for %%W in (mem memw meml port portw ptr addr ofs seg cseg dseg sseg) do if /i "!fn%dp%!"=="%%W" call :err "'%%W' (direct memory, port or address access) is not available in a batch program"
        call :err "unknown identifier '!fn%dp%!'"
      )
    ) else (
      %ADV%
      call :expr
      set "fc%dp%="
      for %%W in (integer longint cardinal longword smallint int64 qword) do if /i "!fn%dp%!"=="%%W" set "fc%dp%=1"
      if /i "!fn%dp%!"=="byte" set "fc%dp%=&255"
      if /i "!fn%dp%!"=="word" set "fc%dp%=&65535"
      if /i "!fn%dp%!"=="shortint" set "fc%dp%=s8"
      if /i "!fn%dp%!"=="char" set "fc%dp%=c"
      if /i "!fn%dp%!"=="boolean" set "fc%dp%=b"
      if defined fc%dp% (
        rem value typecast to a built-in ordinal type: Integer(x), Byte(x), Char(x)
        %POP%
        if "!xt!"=="5" call :err "cannot typecast a real value"
        if "!fc%dp%:~0,1!"=="&" (
          if "!xq!"=="c" (set /a "xv=(!xv!)!fc%dp%!") else (
            set "xv=((!xv!)!fc%dp%!)"
            set "xq=e"
            set "xn="
          )
        ) else if "!fc%dp%!"=="s8" (
          if "!xq!"=="c" (set /a "xv=((!xv!)+128&255)-128") else (
            set "xv=(((!xv!)+128&255)-128)"
            set "xq=e"
            set "xn="
          )
        )
        set "xt=1"
        if "!fc%dp%!"=="c" set "xt=3"
        if "!fc%dp%!"=="b" set "xt=2"
        %PUSH%
      ) else if /i "!fn%dp%!"=="ord" (
        for %%X in (!xsp!) do set "XT%%X=1"
      ) else if /i "!fn%dp%!"=="chr" (
        for %%X in (!xsp!) do set "XT%%X=3"
      ) else if /i "!fn%dp%!"=="succ" (
        %POP%
        set "ft%dp%=!xt!"
        if "!xq!"=="c" (set /a "xv=!xv!+1") else (
          set "xv=(!xv!+1)"
          set "xq=e"
        )
        set "xt=!ft%dp%!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="pred" (
        %POP%
        set "ft%dp%=!xt!"
        if "!xq!"=="c" (set /a "xv=!xv!-1") else (
          set "xv=(!xv!-1)"
          set "xq=e"
        )
        set "xt=!ft%dp%!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="abs" (
        %POP%
        for %%C in (!xt!) do set "fc%dp%=!TC%%C!"
        if "!fc%dp%!"=="R" (
          if "!xq!"=="c" (
            if "!xv:~0,1!"=="-" set "xv=!xv:~1!"
          ) else (
            %TMP%
            echo(set "!tn!=!xv!"
            echo(if "!@B!!tn!:~0,1!@B!"=="-" set "!tn!=!@B!!tn!:~1!@B!"
            set "xv=!@B!!tn!!@B!" & set "xq=s" & set "xn=!tn!"
          )
          set "xt=5"
        ) else (
          if "!xq!"=="c" (
            if !xv! LSS 0 set /a "xv=-!xv!"
          ) else (
            %TMP%
            echo(set /a "!tn!=!xv!"
            echo(if !@B!!tn!!@B! LSS 0 set /a "!tn!=-!tn!"
            set "xv=!tn!" & set "xq=s" & set "xn=!tn!"
          )
          set "xt=1"
        )
        %PUSH%
      ) else if /i "!fn%dp%!"=="sqr" (
        %POP%
        for %%C in (!xt!) do set "fc%dp%=!TC%%C!"
        if "!fc%dp%!"=="R" (
          set "USE_REAL=1"
          echo(set "@ra=!xv!"
          echo(set "@rb=!xv!"
          echo(call :@rmul
          %TMP%
          echo(set "!tn!=!@B!@rr!@B!"
          set "xv=!@B!!tn!!@B!" & set "xq=s" & set "xn=!tn!" & set "xt=5"
        ) else (
          if "!xq!"=="c" (set /a "xv=!xv!*!xv!") else (
            set "xv=(!xv!*!xv!)"
            set "xq=e"
          )
          set "xt=1"
        )
        %PUSH%
      ) else if /i "!fn%dp%!"=="sqrt" (
        %POP%
        call :toreal
        echo(set "@ra=!xv!"
        echo(call :@rsqrt
        %TMP%
        echo(set "!tn!=!@B!@rr!@B!"
        set "xv=!@B!!tn!!@B!" & set "xq=s" & set "xn=!tn!" & set "xt=5"
        %PUSH%
      ) else if /i "!fn%dp%!"=="paramstr" (
        %POP%
        if not "!xq!"=="c" if not "!xq!"=="s" call :mat
        if "!xq!"=="c" (set "pz_=!xv!") else set "pz_=!@B!!xn!!@B!"
        %TMP%
        echo(for !@P!!@P!# in (!pz_!^) do set "!tn!=!@B!@A!@P!!@P!#!@B!"
        set "xv=!@B!!tn!!@B!" & set "xt=4" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="lo" (
        %POP%
        set "xv=((!xv!)!@A!255)" & set "xt=1" & set "xq=e" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="hi" (
        %POP%
        set "xv=(((!xv!)!@G!!@G!8)!@A!255)" & set "xt=1" & set "xq=e" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="swap" (
        %POP%
        set "xv=((((!xv!)!@A!255)!@L!!@L!8)!@V!(((!xv!)!@G!!@G!8)!@A!255))" & set "xt=1" & set "xq=e" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="sin" (
        call :rfunc @rsin
      ) else if /i "!fn%dp%!"=="cos" (
        call :rfunc @rcos
      ) else if /i "!fn%dp%!"=="exp" (
        call :rfunc @rexp
      ) else if /i "!fn%dp%!"=="ln" (
        call :rfunc @rln
      ) else if /i "!fn%dp%!"=="arctan" (
        call :rfunc @ratan
      ) else if /i "!fn%dp%!"=="power" (
        call :b_power
      ) else if /i "!fn%dp%!"=="max" (
        call :b_minmax GTR
      ) else if /i "!fn%dp%!"=="min" (
        call :b_minmax LSS
      ) else if /i "!fn%dp%!"=="uppercase" (
        call :b_case 0
      ) else if /i "!fn%dp%!"=="lowercase" (
        call :b_case 1
      ) else if /i "!fn%dp%!"=="trim" (
        call :b_trim
      ) else if /i "!fn%dp%!"=="floattostr" (
        %POP%
        call :toreal
        echo(set "@ra=!xv!"
        echo(set /a "@wn=0, @wd=-1"
        echo(call :@rfmt
        %TMP%
        echo(set "!tn!=!@B!@w:~1!@B!"
        set "xv=!@B!!tn!!@B!" & set "xt=4" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="trunc" (
        %POP%
        call :toreal
        echo(set "@ra=!xv!"
        echo(call :@rtrunc
        %TMP%
        echo(set "!tn!=!@B!@ri!@B!"
        set "xv=!tn!" & set "xq=s" & set "xn=!tn!" & set "xt=1"
        %PUSH%
      ) else if /i "!fn%dp%!"=="round" (
        %POP%
        call :toreal
        echo(set "@ra=!xv!"
        echo(call :@rround
        %TMP%
        echo(set "!tn!=!@B!@ri!@B!"
        set "xv=!tn!" & set "xq=s" & set "xn=!tn!" & set "xt=1"
        %PUSH%
      ) else if /i "!fn%dp%!"=="int" (
        %POP%
        call :toreal
        echo(set "@ra=!xv!"
        echo(call :@rtrunc
        echo(call :@ri2r
        %TMP%
        echo(set "!tn!=!@B!@rr!@B!"
        set "xv=!@B!!tn!!@B!" & set "xq=s" & set "xn=!tn!" & set "xt=5"
        %PUSH%
      ) else if /i "!fn%dp%!"=="frac" (
        %POP%
        call :toreal
        echo(set "@ra=!xv!"
        echo(call :@rtrunc
        echo(call :@ri2r
        echo(set "@rb=!@B!@rr!@B!"
        echo(call :@rsub
        %TMP%
        echo(set "!tn!=!@B!@rr!@B!"
        set "xv=!@B!!tn!!@B!" & set "xq=s" & set "xn=!tn!" & set "xt=5"
        %PUSH%
      ) else if /i "!fn%dp%!"=="odd" (
        %POP%
        if "!xq!"=="c" (set /a "xv=!xv!&1") else (
          set "xv=(!xv!!@A!1)"
          set "xq=e"
        )
        set "xt=2"
        %PUSH%
      ) else if /i "!fn%dp%!"=="random" (
        %POP%
        %TMP%
        echo(set /a "!tn!=(!@B!random!@B!*32768+!@B!random!@B!)!@P!!@P!(!xv!)"
        set "xv=!tn!" & set "xt=1" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="length" (
        %POP%
        for %%C in (!xt!) do set "fc%dp%=!TC%%C!"
        if "!fc%dp%!"=="A" (
          for %%C in (!xt!) do (
            set "fy%dp%=!TDY%%C!"
            set /a "fz%dp%=THI%%C-TLO%%C+1"
          )
          if "!fy%dp%!"=="1" (
            %TMP%
            echo(set /a "!tn!=!xv!#n"
            set "xv=!tn!" & set "xq=s" & set "xn=!tn!"
          ) else (
            set "xv=!fz%dp%!" & set "xq=c"
          )
        ) else if "!fc%dp%!"=="O" (
          set "xv=1" & set "xq=c"
        ) else (
          echo(set "@s=!xv!"
          call :copylib STRLEN
          %TMP%
          echo(set "!tn!=!@B!@n!@B!"
          set "xv=!tn!" & set "xq=s" & set "xn=!tn!"
        )
        set "xt=1"
        %PUSH%
      ) else if /i "!fn%dp%!"=="upcase" (
        %POP%
        if not "!xq!"=="c" if not "!xq!"=="s" call :mat
        %TMP%
        echo(set /a "!tn!=!xv!"
        echo(if !@B!!tn!!@B! GEQ 97 if !@B!!tn!!@B! LEQ 122 set /a "!tn!-=32"
        set "xv=!tn!" & set "xt=3" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="lowercase" (
        %POP%
        if not "!xq!"=="c" if not "!xq!"=="s" call :mat
        %TMP%
        echo(set /a "!tn!=!xv!"
        echo(if !@B!!tn!!@B! GEQ 65 if !@B!!tn!!@B! LEQ 90 set /a "!tn!+=32"
        set "xv=!tn!" & set "xt=3" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="copy" (
        %POP%
        call :convert 4
        set "fa%dp%=!xv!"
        %ADV%
        call :expr
        %POP%
        set "fb%dp%=!xv!"
        set "fk%dp%=8191"
        if "!tk!!tv!"=="O," (
          %ADV%
          call :expr
          %POP%
          set "fk%dp%=!xv!"
        )
        echo(set "@s=.!fa%dp%!"
        echo(set /a "@i=!fb%dp%!, @k=!fk%dp%!"
        echo(if !@B!@i!@B! LSS 1 set "@i=1"
        echo(if !@B!@k!@B! LSS 0 set "@k=0"
        %TMP%
        echo(for /f "tokens=1,2" !@P!!@P!a in ("!@B!@i!@B! !@B!@k!@B!"^) do set "!tn!=!@B!@s:~!@P!!@P!a,!@P!!@P!b!@B!"
        set "xv=!@B!!tn!!@B!" & set "xt=4" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="pos" (
        %POP%
        call :convert 4
        set "fa%dp%=!xv!"
        %ADV%
        call :expr
        %POP%
        call :convert 4
        echo(set "@a=!fa%dp%!"
        echo(set "@s=!xv!"
        call :copylib POS
        %TMP%
        echo(set "!tn!=!@B!@n!@B!"
        set "xv=!tn!" & set "xt=1" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else if /i "!fn%dp%!"=="concat" (
        %POP%
        call :convert 4
        set "fa%dp%=!xv!"
        for /l %%_ in (1,1,8) do if "!tk!!tv!"=="O," for /l %%_ in (1,1,8) do if "!tk!!tv!"=="O," (
          %ADV%
          call :expr
          %POP%
          call :convert 4
          set "fa%dp%=!fa%dp%!!xv!"
        )
        set "xv=!fa%dp%!" & set "xt=4" & set "xq=e" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="inttostr" (
        %POP%
        if not "!xq!"=="c" if not "!xq!"=="s" call :mat
        if "!xq!"=="c" (set "xv=!xv!") else set "xv=!@B!!xn!!@B!"
        set "xt=4" & set "xq=e" & set "xn="
        %PUSH%
      ) else if /i "!fn%dp%!"=="strtoint" (
        %POP%
        %TMP%
        echo(set "@w=!xv!"
        echo(set /a "!tn!=@w"
        set "xv=!tn!" & set "xt=1" & set "xq=s" & set "xn=!tn!"
        %PUSH%
      ) else call :err "unknown function '!fn%dp%!'"
      if not "!tk!!tv!"=="O)" call :err "')' expected"
      %ADV%
    )
  )
  set /a dp-=1
  exit /b 0
)

rem ===========================================================================
rem Runtime library: lines ::#NAME: are copied into generated programs.
rem ===========================================================================
::#PRO: @echo off
::#PRO: setlocal DisableDelayedExpansion
::#PRO: for /f "tokens=1* delims=:" %%a in ('%SystemRoot%\System32\findstr.exe /b /c:"::@" "%~f0"') do set "%%a=%%b"
::#PRO: set "@B=!"
::#PRO: set "@Q=""
::#PRO: set "@CA=^"
::#PRO: set @LF=^
::#PRO:
::#PRO:
::#PRO: set "@AC=0"
::#PRO: set "@A0=%~f0"
::#PRO: for %%a in (%*) do (set /a "@AC+=1" & call set "@A%%@AC%%=%%~a")
::#PRO: setlocal EnableDelayedExpansion
::#PRO: set "SP=0"
::#PRO: set "OUT="
::#PRO: set "@HP=0"
::#PRO: call :@ctlinit
::#PRO: goto :MAIN
::#PRO: rem @rdln: next input line -> @IN (prompt: pending OUT); @rdl0: without prompt.
::#PRO: rem set /p does not split a bare LF, so text with LF line ends arrives as
::#PRO: rem a block of up to 1023 bytes: keep it in @IB and hand out one line per call.
::#PRO: rem errorlevel 1 when nothing could be read.
::#PRO: :@rdln
::#PRO: set "@PR=!OUT!"
::#PRO: goto :@rdl1
::#PRO: :@rdl0
::#PRO: set "@PR="
::#PRO: :@rdl1
::#PRO: if defined @IB goto :@rdlb
::#PRO: set "@IN="
::#PRO: set /p "@IN=!@PR!"
::#PRO: if not defined @IN exit /b 1
::#PRO: for %%L in ("!@LF!") do if "!@IN!"=="!@IN:%%~L=!" exit /b 0
::#PRO: set "@IB=!@IN!"
::#PRO: set "@PR="
::#PRO: :@rdlb
::#PRO: if defined @PR (
::#PRO: <nul set /p "=!@PR!"
::#PRO: set "@PR="
::#PRO: )
::#PRO: set "@IR="
::#PRO: for %%L in ("!@LF!") do set "@IR=!@IB:*%%~L=!"
::#PRO: if "!@IR!"=="!@IB!" (
::#PRO: set "@IN="
::#PRO: set /p "@IN="
::#PRO: if defined @IN (
::#PRO: set "@IB=!@IB!!@IN!"
::#PRO: goto :@rdlb
::#PRO: )
::#PRO: set "@IN=!@IB!"
::#PRO: set "@IB="
::#PRO: exit /b 0
::#PRO: )
::#PRO: set "@t=#!@IB!"
::#PRO: set "@n=0"
::#PRO: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@n+=%%#" & set "@t=!@t:~%%#!")
::#PRO: set "@t=#!@IR!"
::#PRO: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@n-=%%#" & set "@t=!@t:~%%#!")
::#PRO: set /a "@n-=1"
::#PRO: for %%# in (!@n!) do set "@IN=!@IB:~0,%%#!"
::#PRO: set "@IB=!@IR!"
::#PRO: exit /b 0
::#PRO: :@mktmp
::#PRO: set "@TD=!TEMP!\pc_r!RANDOM!!RANDOM!"
::#PRO: md "!@TD!" 2>nul || goto :@mktmp
::#PRO: exit /b 0
::#ORD: set "@rd="
::#ORD: if "!@ch!"=="" set "@rd=0"
::#ORD: if "!@ch!"==" " set "@rd=32"
::#ORD: if "!@ch!"=="!@B!" set "@rd=33"
::#ORD: if "!@ch!"=="!@Q!" set "@rd=34"
::#ORD: if "!@ch!"==":" set "@rd=58"
::#ORD: if "!@ch!"==";" set "@rd=59"
::#ORD: if "!@ch!"=="=" set "@rd=61"
::#ORD: if "!@ch!"=="!@CA!" set "@rd=94"
::#ORD: if "!@ch!"=="!@LF!" set "@rd=10"
::#ORD: if defined @C13 if "!@ch!"=="!@C13:~1!" set "@rd=13"
::#ORD: if not defined @rd for /f "delims=" %%# in ("!@ch!") do set "@rd=!@O%%#!"
::#ORD: if not defined @rd set "@rd=63"
::#ORD: if !@rd! GEQ 65 if !@rd! LEQ 90 for %%# in (!@rd!) do if not "!@ch!"=="!@C%%#:~1!" set /a "@rd+=32"
::#RDTOK: set "@IT="
::#RDTOK: for /f "tokens=1*" %%# in ("!@IN!") do (set "@IT=%%#" & set "@IN=%%$")
::#RDTOK: if not defined @IT (call :@rdl0 & for /f "tokens=1*" %%# in ("!@IN!") do (set "@IT=%%#" & set "@IN=%%$"))
::#RDTOK: if defined @IT if "!@IT:~0,1!"=="0" for /f "tokens=* delims=0" %%# in ("!@IT!0") do (set "@IT=%%#" & set "@IT=!@IT:~0,-1!")
::#STRLEN: set "@t=#!@s!"
::#STRLEN: set "@n=0"
::#STRLEN: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@n+=%%#" & set "@t=!@t:~%%#!")
::#POS: set "@t=#!@a!"
::#POS: set "@m=0"
::#POS: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@m+=%%#" & set "@t=!@t:~%%#!")
::#POS: set "@t=#!@s!"
::#POS: set "@L=0"
::#POS: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@L+=%%#" & set "@t=!@t:~%%#!")
::#POS: set /a "@L-=@m"
::#POS: set "@n=0"
::#POS: if !@m! GTR 0 for /l %%# in (0,1,!@L!) do if !@n!==0 for %%$ in (!@m!) do if "!@s:~%%#,%%$!"=="!@a!" set /a "@n=%%#+1"
::#SCMP: :@scmp
::#SCMP: (
::#SCMP: set "@sc=0"
::#SCMP: set "@sa=.!@sa!"
::#SCMP: set "@sb=.!@sb!"
::#SCMP: set "@t=#!@sa!"
::#SCMP: set "@n=0"
::#SCMP: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@n+=%%#" & set "@t=!@t:~%%#!")
::#SCMP: for /l %%_ in (1,1,!@n!) do if !@sc!==0 if not "!@sa:~%%_,1!"=="!@sb:~%%_,1!" (
::#SCMP: set "@ch=!@sa:~%%_,1!"
::#SCMP: call :@rddc
::#SCMP: set "@sx=!@rd!"
::#SCMP: set "@ch=!@sb:~%%_,1!"
::#SCMP: call :@rddc
::#SCMP: if !@sx! LSS !@rd! (set "@sc=-1") else set "@sc=1"
::#SCMP: )
::#SCMP: exit /b 0
::#SCMP: )
::#SCMP: :@rddc
::#SCMP: (
::#ORDC: exit /b 0
::#ORDC: )
::#PAD: :@pad
::#PAD: (
::#PAD: set "@t=#!@w!"
::#PAD: set "@n=0"
::#PAD: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@t:~%%#,1!"=="" (set /a "@n+=%%#" & set "@t=!@t:~%%#!")
::#PAD: set "@t=                                                                                                                                                                                                                                                "
::#PAD: if !@n! LSS !@wn! (set /a "@k=@wn-@n" & for %%# in (!@k!) do set "@w=!@t:~0,%%#!!@w!")
::#PAD: exit /b 0
::#PAD: )
::#RCHK: :@rerr
::#RCHK: (
::#RCHK: if defined OUT echo(!OUT!
::#RCHK: >&2 echo Runtime error 201: range check error
::#RCHK: call :@halt 2>nul
::#RCHK: )
::#HALT: :@halt
::#HALT: ()
::#REAL: :@rnorm
::#REAL: (
::#REAL: if !@xm!==0 (
::#REAL: set "@rr=0:0"
::#REAL: exit /b 0
::#REAL: )
::#REAL: set "@xs="
::#REAL: if !@xm! LSS 0 (
::#REAL: set "@xs=-"
::#REAL: set /a "@xm=-@xm"
::#REAL: )
::#REAL: for /l %%_ in (1,1,4) do if !@xm! GEQ 100000000 (
::#REAL: set /a "@xd=@xm%%10, @xm/=10, @xe+=1"
::#REAL: if !@xd! GEQ 5 set /a "@xm+=1"
::#REAL: )
::#REAL: for /l %%_ in (1,1,9) do if !@xm! LSS 10000000 set /a "@xm*=10, @xe-=1"
::#REAL: set "@rr=!@xs!!@xm!:!@xe!"
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@radd
::#REAL: (
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@rb!") do set /a "@xb=%%a, @xq=%%b"
::#REAL: if !@xa!==0 (
::#REAL: set "@rr=!@rb!"
::#REAL: exit /b 0
::#REAL: )
::#REAL: if !@xb!==0 (
::#REAL: set "@rr=!@ra!"
::#REAL: exit /b 0
::#REAL: )
::#REAL: if !@xp! LSS !@xq! set /a "@xt=@xa, @xa=@xb, @xb=@xt, @xt=@xp, @xp=@xq, @xq=@xt"
::#REAL: set /a "@xd=@xp-@xq-1, @xm=@xa*10, @xe=@xp-1"
::#REAL: if !@xd! LSS 0 (set /a "@xm+=@xb*10") else if !@xd! LEQ 9 for %%k in (!@xd!) do set /a "@xm+=(@xb+(@xb>>31|1)*(@T%%k/2))/@T%%k"
::#REAL: call :@rnorm
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rsub
::#REAL: (
::#REAL: if "!@rb:~0,1!"=="-" (set "@rb=!@rb:~1!") else if not "!@rb!"=="0:0" set "@rb=-!@rb!"
::#REAL: call :@radd
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rmul
::#REAL: (
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@rb!") do set /a "@xb=%%a, @xq=%%b"
::#REAL: set "@rr=0:0"
::#REAL: if !@xa!==0 exit /b 0
::#REAL: if !@xb!==0 exit /b 0
::#REAL: set "@xs=1"
::#REAL: if !@xa! LSS 0 set /a "@xa=-@xa, @xs=-@xs"
::#REAL: if !@xb! LSS 0 set /a "@xb=-@xb, @xs=-@xs"
::#REAL: set /a "@xh1=@xa/10000, @xl1=@xa%%10000, @xh2=@xb/10000, @xl2=@xb%%10000"
::#REAL: set /a "@xt=@xh1*@xl2+@xl1*@xh2+(@xl1*@xl2)/10000"
::#REAL: set /a "@xm=@xh1*@xh2+@xt/10000, @xr=@xt%%10000, @xe=@xp+@xq+8"
::#REAL: if !@xm! LSS 10000000 set /a "@xm=@xm*10+@xr/1000, @xr=(@xr%%1000)*10, @xe-=1"
::#REAL: if !@xr! GEQ 5000 set /a "@xm+=1"
::#REAL: set /a "@xm*=@xs"
::#REAL: call :@rnorm
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rdiv
::#REAL: (
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@rb!") do set /a "@xb=%%a, @xq=%%b"
::#REAL: if !@xb!==0 (
::#REAL: if defined OUT echo(!OUT!
::#REAL: >&2 echo Runtime error 200: division by zero
::#REAL: call :@halt 2>nul
::#REAL: )
::#REAL: set "@rr=0:0"
::#REAL: if !@xa!==0 exit /b 0
::#REAL: set "@xs=1"
::#REAL: if !@xa! LSS 0 set /a "@xa=-@xa, @xs=-@xs"
::#REAL: if !@xb! LSS 0 set /a "@xb=-@xb, @xs=-@xs"
::#REAL: set /a "@xg=0, @xr=@xa"
::#REAL: for /l %%_ in (1,1,9) do set /a "@xg=@xg*10+@xr/@xb, @xr=(@xr%%@xb)*10"
::#REAL: if !@xg! LSS 100000000 set /a "@xd=@xr/@xb"
::#REAL: if !@xg! LSS 100000000 if !@xd! GEQ 5 set /a "@xg+=1"
::#REAL: set /a "@xm=@xg*@xs, @xe=@xp-@xq-8"
::#REAL: call :@rnorm
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rcmp
::#REAL: (
::#REAL: set "@xw=!@rb!"
::#REAL: call :@rsub
::#REAL: set "@rb=!@xw!"
::#REAL: set "@sc=0"
::#REAL: if "!@rr:~0,1!"=="-" (set "@sc=-1") else if not "!@rr!"=="0:0" set "@sc=1"
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@ri2r
::#REAL: (
::#REAL: set /a "@xm=@ri, @xe=0"
::#REAL: call :@rnorm
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rtrunc
::#REAL: (
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#REAL: if !@xp! GEQ 0 (
::#REAL: for %%k in (!@xp!) do set /a "@ri=@xa*@T%%k"
::#REAL: ) else if !@xp! LSS -9 (set "@ri=0") else (
::#REAL: set /a "@xk=-@xp"
::#REAL: for %%k in (!@xk!) do set /a "@ri=@xa/@T%%k"
::#REAL: )
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rround
::#REAL: (
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#REAL: if !@xp! GEQ 0 (
::#REAL: for %%k in (!@xp!) do set /a "@ri=@xa*@T%%k"
::#REAL: ) else if !@xp! LSS -9 (set "@ri=0") else (
::#REAL: set /a "@xk=-@xp"
::#REAL: for %%k in (!@xk!) do set /a "@ri=(@xa+(@xa>>31|1)*(@T%%k/2))/@T%%k"
::#REAL: )
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rsqrt
::#REAL: (
::#REAL: set "@xx=!@ra!"
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#REAL: set "@rr=0:0"
::#REAL: if !@xa! LEQ 0 exit /b 0
::#REAL: set /a "@xq=@xp&1"
::#REAL: if !@xq!==1 set /a "@xa*=10, @xp-=1"
::#REAL: set "@xg=31623"
::#REAL: for /l %%_ in (1,1,14) do set /a "@xg=(@xg+@xa/@xg)/2"
::#REAL: set /a "@xm=@xg, @xe=@xp/2"
::#REAL: call :@rnorm
::#REAL: set "@xy=!@rr!"
::#REAL: for /l %%_ in (1,1,2) do (
::#REAL: set "@ra=!@xx!"
::#REAL: set "@rb=!@xy!"
::#REAL: call :@rdiv
::#REAL: set "@ra=!@rr!"
::#REAL: set "@rb=!@xy!"
::#REAL: call :@radd
::#REAL: set "@ra=!@rr!"
::#REAL: set "@rb=50000000:-8"
::#REAL: call :@rmul
::#REAL: set "@xy=!@rr!"
::#REAL: )
::#REAL: set "@ra=!@xx!"
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rrand
::#REAL: (
::#REAL: set /a "@xm=(!random!*32768+!random!)%%100000000, @xe=-8"
::#REAL: call :@rnorm
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rfmt
::#REAL: (
::#REAL: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#REAL: set "@xs="
::#REAL: if !@xa! LSS 0 (
::#REAL: set "@xs=-"
::#REAL: set /a "@xa=-@xa"
::#REAL: )
::#REAL: if !@wd! LSS 0 (
::#REAL: if !@xa!==0 (set "@w=0.0000000000E+00") else (
::#REAL: set /a "@xe=@xp+7"
::#REAL: set "@xt=!@xa!000"
::#REAL: set "@w=!@xt:~0,1!.!@xt:~1!"
::#REAL: set "@xg=+"
::#REAL: if !@xe! LSS 0 (
::#REAL: set "@xg=-"
::#REAL: set /a "@xe=-@xe"
::#REAL: )
::#REAL: if !@xe! LSS 10 set "@xe=0!@xe!"
::#REAL: set "@w=!@w!E!@xg!!@xe!"
::#REAL: )
::#REAL: if "!@xs!"=="-" (set "@w=-!@w!") else set "@w= !@w!"
::#REAL: ) else (
::#REAL: set /a "@xk=@xp+@wd"
::#REAL: if !@xa!==0 set "@xk=0"
::#REAL: if !@xk! GEQ 0 (
::#REAL: set "@xt=!@xa!"
::#REAL: for /l %%_ in (1,1,!@xk!) do set "@xt=!@xt!0"
::#REAL: ) else if !@xk! LSS -9 (set "@xt=0") else (
::#REAL: set /a "@xk=-@xk"
::#REAL: for %%k in (!@xk!) do set /a "@xt=(@xa+@T%%k/2)/@T%%k"
::#REAL: )
::#REAL: for %%d in (!@wd!) do for /l %%_ in (0,1,%%d) do if "!@xt:~%%d,1!"=="" set "@xt=0!@xt!"
::#REAL: if !@wd! GTR 0 (for %%d in (!@wd!) do set "@w=!@xt:~0,-%%d!.!@xt:~-%%d!") else set "@w=!@xt!"
::#REAL: if "!@xs!"=="-" set "@w=-!@w!"
::#REAL: )
::#REAL: set "@xt=#!@w!"
::#REAL: set "@xn=0"
::#REAL: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@xt:~%%#,1!"=="" (set /a "@xn+=%%#" & set "@xt=!@xt:~%%#!")
::#REAL: if !@xn! LSS !@wn! (
::#REAL: set "@xt=                                                                                                                                                                                                        "
::#REAL: set /a "@xk=@wn-@xn"
::#REAL: for %%# in (!@xk!) do set "@w=!@xt:~0,%%#!!@w!"
::#REAL: )
::#REAL: exit /b 0
::#REAL: )
::#REAL: :@rparse
::#REAL: (
::#REAL: set "@rr=0:0"
::#REAL: if not defined @w exit /b 0
::#REAL: set "@xt=!@w: =!"
::#REAL: set "@xs=1"
::#REAL: if "!@xt:~0,1!"=="-" (
::#REAL: set "@xs=-1"
::#REAL: set "@xt=!@xt:~1!"
::#REAL: ) else if "!@xt:~0,1!"=="+" set "@xt=!@xt:~1!"
::#REAL: set "@xu="
::#REAL: set "@xv="
::#REAL: for /f "tokens=1,2 delims=eE" %%a in ("!@xt!") do (
::#REAL: set "@xu=%%a"
::#REAL: set "@xv=%%b"
::#REAL: )
::#REAL: if not defined @xv set "@xv=0"
::#REAL: set "@xi="
::#REAL: set "@xf="
::#REAL: for /f "tokens=1,2 delims=." %%a in ("0!@xu!.") do (
::#REAL: set "@xi=%%a"
::#REAL: set "@xf=%%b"
::#REAL: )
::#REAL: set "@xt=#!@xf!"
::#REAL: set "@xn=0"
::#REAL: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@xt:~%%#,1!"=="" (set /a "@xn+=%%#" & set "@xt=!@xt:~%%#!")
::#REAL: set "@xd=!@xi!!@xf!"
::#REAL: for /f "tokens=* delims=0" %%a in ("!@xd!") do set "@xd=%%a"
::#REAL: if "!@xd:~0,1!"=="0" set "@xd="
::#REAL: set "@rr=0:0"
::#REAL: if not defined @xd exit /b 0
::#REAL: set /a "@xe=@xv-@xn"
::#REAL: set "@xt=#!@xd!"
::#REAL: set "@xk=0"
::#REAL: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@xt:~%%#,1!"=="" (set /a "@xk+=%%#" & set "@xt=!@xt:~%%#!")
::#REAL: if !@xk! GTR 9 (
::#REAL: set /a "@xe+=@xk-9"
::#REAL: set "@xd=!@xd:~0,9!"
::#REAL: )
::#REAL: set /a "@xm=@xd*@xs"
::#REAL: call :@rnorm
::#REAL: exit /b 0
::#REAL: )
::#FILE: :@fassign
::#FILE: (
::#FILE: for %%f in (!@F!) do set "%%f=!@w!"
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@freset
::#FILE: (
::#FILE: for %%f in (!@F!) do (
::#FILE: set "@fn=!%%f!"
::#FILE: set "%%f#n=0"
::#FILE: set "%%f#p=0"
::#FILE: set "%%f#i="
::#FILE: set "%%f#l="
::#FILE: if not exist "!@fn!" (
::#FILE: if defined OUT echo(!OUT!
::#FILE: >&2 echo Runtime error 2: file not found: !@fn!
::#FILE: call :@halt 2>nul
::#FILE: )
::#FILE: call :@mktmp
::#FILE: set "@fq=!@TD!\t.txt"
::#FILE: %SystemRoot%\System32\find.exe /n /v "" <"!@fn!" >"!@fq!"
::#FILE: for /f %%c in ('%SystemRoot%\System32\find.exe /c /v "" ^< "!@fq!"') do set "%%f#n=%%c"
::#FILE: <"!@fq!" (for /l %%i in (1,1,!%%f#n!) do (set "@fl=" & set /p "@fl=" & set "%%f_%%i=!@fl:*]=!"))
::#FILE: del "!@fq!" 2>nul
::#FILE: rd "!@TD!" 2>nul
::#FILE: )
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@frewrite
::#FILE: (
::#FILE: for %%f in (!@F!) do (
::#FILE: set "@fn=!%%f!"
::#FILE: set "%%f#b="
::#FILE: break>"!@fn!"
::#FILE: )
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@fappend
::#FILE: (
::#FILE: for %%f in (!@F!) do set "%%f#b="
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@fwrite
::#FILE: (
::#FILE: for %%f in (!@F!) do set "%%f#b=!%%f#b!!@FB!"
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@fwln
::#FILE: (
::#FILE: for %%f in (!@F!) do (
::#FILE: set "@fn=!%%f!"
::#FILE: set "@fl=!%%f#b!!@FB!"
::#FILE: set "%%f#b="
::#FILE: >>"!@fn!" echo(!@fl!
::#FILE: )
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@fclose
::#FILE: (
::#FILE: for %%f in (!@F!) do if defined %%f#b (
::#FILE: set "@fn=!%%f!"
::#FILE: >>"!@fn!" <nul set /p "=!%%f#b!"
::#FILE: set "%%f#b="
::#FILE: )
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@fnext
::#FILE: (
::#FILE: for %%f in (!@F!) do (
::#FILE: set /a "%%f#p+=1"
::#FILE: for %%p in (!%%f#p!) do set "@IN=!%%f_%%p!"
::#FILE: )
::#FILE: set "@INL=1"
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@fload
::#FILE: (
::#FILE: for %%f in (!@F!) do (
::#FILE: set "@IN=!%%f#i!"
::#FILE: set "@INL=!%%f#l!"
::#FILE: )
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@fsave
::#FILE: (
::#FILE: for %%f in (!@F!) do (
::#FILE: set "%%f#i=!@IN!"
::#FILE: set "%%f#l=!@INL!"
::#FILE: )
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@feof
::#FILE: (
::#FILE: set "@fe=0"
::#FILE: for %%f in (!@F!) do if !%%f#p! GEQ !%%f#n! if "!%%f#i!"=="" set "@fe=1"
::#FILE: exit /b 0
::#FILE: )
::#FILE: :@ferase
::#FILE: (
::#FILE: for %%f in (!@F!) do del "!%%f!" 2>nul
::#FILE: exit /b 0
::#FILE: )
::#SEOF: :@seof
::#SEOF: (
::#SEOF: set "@fe=0"
::#SEOF: if not defined @INL if not defined @EOF (
::#SEOF: call :@rdln
::#SEOF: set "OUT="
::#SEOF: if errorlevel 1 (set "@EOF=1") else set "@INL=1"
::#SEOF: )
::#SEOF: if defined @EOF set "@fe=1"
::#SEOF: exit /b 0
::#SEOF: )
::#RDTOKF: set "@IT="
::#RDTOKF: for /f "tokens=1*" %%# in ("!@IN!") do (set "@IT=%%#" & set "@IN=%%$")
::#RDTOKF: if not defined @IT (call :@fnext & for /f "tokens=1*" %%# in ("!@IN!") do (set "@IT=%%#" & set "@IN=%%$"))
::#MATH: :@rexp
::#MATH: (
::#MATH: set "@ya=!@ra!"
::#MATH: set "@yk=0"
::#MATH: for /f "tokens=1,2 delims=:" %%a in ("!@ya!") do set /a "@xa=%%a, @xp=%%b"
::#MATH: if !@xa! LSS 0 set /a "@xa=-@xa"
::#MATH: for /l %%_ in (1,1,40) do if !@xp! GTR -9 (
::#MATH: set "@ra=!@ya!"
::#MATH: set "@rb=50000000:-8"
::#MATH: call :@rmul
::#MATH: set "@ya=!@rr!"
::#MATH: set /a "@yk+=1"
::#MATH: for /f "tokens=1,2 delims=:" %%a in ("!@ya!") do set /a "@xp=%%b"
::#MATH: )
::#MATH: set "@ys=10000000:-7"
::#MATH: set "@yt=10000000:-7"
::#MATH: for /l %%n in (1,1,12) do (
::#MATH: set "@ra=!@yt!"
::#MATH: set "@rb=!@ya!"
::#MATH: call :@rmul
::#MATH: set "@ra=!@rr!"
::#MATH: set /a "@ri=%%n"
::#MATH: call :@ri2r
::#MATH: set "@rb=!@rr!"
::#MATH: call :@rdiv
::#MATH: set "@yt=!@rr!"
::#MATH: set "@ra=!@ys!"
::#MATH: set "@rb=!@yt!"
::#MATH: call :@radd
::#MATH: set "@ys=!@rr!"
::#MATH: )
::#MATH: for /l %%_ in (1,1,!@yk!) do (
::#MATH: set "@ra=!@ys!"
::#MATH: set "@rb=!@ys!"
::#MATH: call :@rmul
::#MATH: set "@ys=!@rr!"
::#MATH: )
::#MATH: set "@rr=!@ys!"
::#MATH: exit /b 0
::#MATH: )
::#MATH: :@rln
::#MATH: (
::#MATH: for /f "tokens=1,2 delims=:" %%a in ("!@ra!") do set /a "@xa=%%a, @xp=%%b"
::#MATH: if !@xa! LEQ 0 (
::#MATH: if defined OUT echo(!OUT!
::#MATH: >&2 echo Runtime error 207: invalid floating point operation
::#MATH: call :@halt 2>nul
::#MATH: )
::#MATH: set /a "@yk=@xp+7"
::#MATH: set /a "@xp=-7"
::#MATH: if !@xa! GEQ 31622777 set /a "@yk+=1, @xp=-8"
::#MATH: set "@ya=!@xa!:!@xp!"
::#MATH: set "@ra=!@ya!"
::#MATH: set "@rb=-10000000:-7"
::#MATH: call :@radd
::#MATH: set "@yn=!@rr!"
::#MATH: set "@ra=!@ya!"
::#MATH: set "@rb=10000000:-7"
::#MATH: call :@radd
::#MATH: set "@rb=!@rr!"
::#MATH: set "@ra=!@yn!"
::#MATH: call :@rdiv
::#MATH: set "@yz=!@rr!"
::#MATH: set "@ra=!@yz!"
::#MATH: set "@rb=!@yz!"
::#MATH: call :@rmul
::#MATH: set "@yq=!@rr!"
::#MATH: set "@ys=!@yz!"
::#MATH: set "@yt=!@yz!"
::#MATH: for /l %%n in (3,2,41) do (
::#MATH: set "@ra=!@yt!"
::#MATH: set "@rb=!@yq!"
::#MATH: call :@rmul
::#MATH: set "@yt=!@rr!"
::#MATH: set /a "@ri=%%n"
::#MATH: call :@ri2r
::#MATH: set "@rb=!@rr!"
::#MATH: set "@ra=!@yt!"
::#MATH: call :@rdiv
::#MATH: set "@ra=!@ys!"
::#MATH: set "@rb=!@rr!"
::#MATH: call :@radd
::#MATH: set "@ys=!@rr!"
::#MATH: )
::#MATH: set "@ra=!@ys!"
::#MATH: set "@rb=20000000:-7"
::#MATH: call :@rmul
::#MATH: set "@ys=!@rr!"
::#MATH: set /a "@ri=@yk"
::#MATH: call :@ri2r
::#MATH: set "@ra=!@rr!"
::#MATH: set "@rb=23025851:-7"
::#MATH: call :@rmul
::#MATH: set "@ra=!@rr!"
::#MATH: set "@rb=!@ys!"
::#MATH: call :@radd
::#MATH: exit /b 0
::#MATH: )
::#MATH: :@rsin
::#MATH: (
::#MATH: set "@yx=!@ra!"
::#MATH: set "@rb=62831853:-7"
::#MATH: call :@rdiv
::#MATH: set "@ra=!@rr!"
::#MATH: call :@rround
::#MATH: call :@ri2r
::#MATH: set "@ra=!@rr!"
::#MATH: set "@rb=62831853:-7"
::#MATH: call :@rmul
::#MATH: set "@ra=!@yx!"
::#MATH: set "@rb=!@rr!"
::#MATH: call :@rsub
::#MATH: set "@yx=!@rr!"
::#MATH: set "@ra=!@yx!"
::#MATH: set "@rb=!@yx!"
::#MATH: call :@rmul
::#MATH: set "@yq=!@rr!"
::#MATH: set "@ys=!@yx!"
::#MATH: set "@yt=!@yx!"
::#MATH: for /l %%n in (2,2,24) do (
::#MATH: set "@ra=!@yt!"
::#MATH: set "@rb=!@yq!"
::#MATH: call :@rmul
::#MATH: set "@yt=!@rr!"
::#MATH: set /a "@ri=-%%n*(%%n+1)"
::#MATH: call :@ri2r
::#MATH: set "@rb=!@rr!"
::#MATH: set "@ra=!@yt!"
::#MATH: call :@rdiv
::#MATH: set "@yt=!@rr!"
::#MATH: set "@ra=!@ys!"
::#MATH: set "@rb=!@yt!"
::#MATH: call :@radd
::#MATH: set "@ys=!@rr!"
::#MATH: )
::#MATH: set "@rr=!@ys!"
::#MATH: exit /b 0
::#MATH: )
::#MATH: :@rcos
::#MATH: (
::#MATH: set "@rb=15707963:-7"
::#MATH: call :@radd
::#MATH: set "@ra=!@rr!"
::#MATH: call :@rsin
::#MATH: exit /b 0
::#MATH: )
::#MATH: :@ratan
::#MATH: (
::#MATH: set "@yx=!@ra!"
::#MATH: set "@yk=0"
::#MATH: for /l %%_ in (1,1,2) do (
::#MATH: set "@ra=!@yx!"
::#MATH: set "@rb=!@yx!"
::#MATH: call :@rmul
::#MATH: set "@ra=!@rr!"
::#MATH: set "@rb=10000000:-7"
::#MATH: call :@radd
::#MATH: set "@ra=!@rr!"
::#MATH: call :@rsqrt
::#MATH: set "@ra=!@rr!"
::#MATH: set "@rb=10000000:-7"
::#MATH: call :@radd
::#MATH: set "@rb=!@rr!"
::#MATH: set "@ra=!@yx!"
::#MATH: call :@rdiv
::#MATH: set "@yx=!@rr!"
::#MATH: set /a "@yk+=1"
::#MATH: )
::#MATH: set "@ra=!@yx!"
::#MATH: set "@rb=!@yx!"
::#MATH: call :@rmul
::#MATH: set "@yq=!@rr!"
::#MATH: set "@ys=!@yx!"
::#MATH: set "@yt=!@yx!"
::#MATH: for /l %%n in (3,2,29) do (
::#MATH: set "@ra=!@yt!"
::#MATH: set "@rb=!@yq!"
::#MATH: call :@rmul
::#MATH: set "@rr=!@rr!"
::#MATH: if "!@rr:~0,1!"=="-" (set "@yt=!@rr:~1!") else set "@yt=-!@rr!"
::#MATH: set /a "@ri=%%n"
::#MATH: call :@ri2r
::#MATH: set "@rb=!@rr!"
::#MATH: set "@ra=!@yt!"
::#MATH: call :@rdiv
::#MATH: set "@ra=!@ys!"
::#MATH: set "@rb=!@rr!"
::#MATH: call :@radd
::#MATH: set "@ys=!@rr!"
::#MATH: )
::#MATH: set "@ra=!@ys!"
::#MATH: set "@rb=40000000:-7"
::#MATH: call :@rmul
::#MATH: exit /b 0
::#MATH: )
::#BFILE: :@breset
::#BFILE: (
::#BFILE: for %%f in (!@F!) do (
::#BFILE: set "@fn=!%%f!"
::#BFILE: set "%%f#n=0"
::#BFILE: set "%%f#p=0"
::#BFILE: set "%%f#w="
::#BFILE: if not exist "!@fn!" (
::#BFILE: if defined OUT echo(!OUT!
::#BFILE: >&2 echo Runtime error 2: file not found: !@fn!
::#BFILE: call :@halt 2>nul
::#BFILE: )
::#BFILE: for %%s in ("!@fn!") do set "@bsz=%%~zs"
::#BFILE: if not "!@bsz!"=="0" (
::#BFILE: call :@mktmp
::#BFILE: set "@bh=!@TD!\b.hex"
::#BFILE: %SystemRoot%\System32\certutil.exe -f -encodehex "!@fn!" "!@bh!" 4 >nul
::#BFILE: for /f %%c in ('%SystemRoot%\System32\find.exe /c /v "" ^< "!@bh!"') do set "@bl=%%c"
::#BFILE: <"!@bh!" (for /l %%i in (1,1,!@bl!) do (
::#BFILE: set "@fl="
::#BFILE: set /p "@fl="
::#BFILE: for %%h in (!@fl!) do (
::#BFILE: set /a "%%f_!%%f#n!=0x%%h"
::#BFILE: set /a "%%f#n+=1"
::#BFILE: )
::#BFILE: ))
::#BFILE: del "!@bh!" 2>nul
::#BFILE: rd "!@TD!" 2>nul
::#BFILE: )
::#BFILE: )
::#BFILE: exit /b 0
::#BFILE: )
::#BFILE: :@brewrite
::#BFILE: (
::#BFILE: for %%f in (!@F!) do (
::#BFILE: set "%%f#n=0"
::#BFILE: set "%%f#p=0"
::#BFILE: set "%%f#w=1"
::#BFILE: )
::#BFILE: exit /b 0
::#BFILE: )
::#BFILE: :@bclose
::#BFILE: (
::#BFILE: for %%f in (!@F!) do if defined %%f#w (
::#BFILE: set "@fn=!%%f!"
::#BFILE: call :@mktmp
::#BFILE: set "@bh=!@TD!\b.hex"
::#BFILE: set "@fl="
::#BFILE: set "@bk=0"
::#BFILE: set /a "@bm=%%f#n-1"
::#BFILE: (for /l %%i in (0,1,!@bm!) do (
::#BFILE: for %%v in (!%%f_%%i!) do set "@fl=!@fl! !@H%%v!"
::#BFILE: set /a "@bk+=1"
::#BFILE: if !@bk!==16 (
::#BFILE: echo(!@fl!
::#BFILE: set "@fl="
::#BFILE: set "@bk=0"
::#BFILE: )
::#BFILE: )
::#BFILE: if defined @fl echo(!@fl!
::#BFILE: ) >"!@bh!"
::#BFILE: if !%%f#n!==0 (break>"!@fn!") else %SystemRoot%\System32\certutil.exe -f -decodehex "!@bh!" "!@fn!" >nul
::#BFILE: del "!@bh!" 2>nul
::#BFILE: rd "!@TD!" 2>nul
::#BFILE: set "%%f#w="
::#BFILE: )
::#BFILE: exit /b 0
::#BFILE: )
::#BFILE: :@bwstr
::#BFILE: (
::#BFILE: set "@bt=#!@bs!"
::#BFILE: set "@bk=0"
::#BFILE: for %%# in (4096 2048 1024 512 256 128 64 32 16 8 4 2 1) do if not "!@bt:~%%#,1!"=="" (set /a "@bk+=%%#" & set "@bt=!@bt:~%%#!")
::#BFILE: if !@bk! GTR 255 set "@bk=255"
::#BFILE: for %%f in (!@F!) do (
::#BFILE: set /a "%%f_!@bo!=@bk"
::#BFILE: set /a "@bo+=1"
::#BFILE: for /l %%k in (1,1,255) do (
::#BFILE: set "@ch="
::#BFILE: if defined @bs set "@ch=!@bs:~0,1!"
::#BFILE: if defined @bs set "@bs=!@bs:~1!"
::#BFILE: if %%k GTR !@bk! set "@ch="
::#BFILE: set "@rd="
::#BFILE: if "!@ch!"=="" set "@rd=0"
::#BFILE: if "!@ch!"==" " set "@rd=32"
::#BFILE: if "!@ch!"=="!@B!" set "@rd=33"
::#BFILE: if "!@ch!"=="!@Q!" set "@rd=34"
::#BFILE: if "!@ch!"==":" set "@rd=58"
::#BFILE: if "!@ch!"==";" set "@rd=59"
::#BFILE: if "!@ch!"=="=" set "@rd=61"
::#BFILE: if "!@ch!"=="!@CA!" set "@rd=94"
::#BFILE: if "!@ch!"=="!@LF!" set "@rd=10"
::#BFILE: if not defined @rd for /f "delims=" %%# in ("!@ch!") do set "@rd=!@O%%#!"
::#BFILE: if not defined @rd set "@rd=63"
::#BFILE: if !@rd! GEQ 65 if !@rd! LEQ 90 for %%# in (!@rd!) do if not "!@ch!"=="!@C%%#:~1!" set /a "@rd+=32"
::#BFILE: set /a "%%f_!@bo!=@rd"
::#BFILE: set /a "@bo+=1"
::#BFILE: )
::#BFILE: )
::#BFILE: exit /b 0
::#BFILE: )
::#BFILE: :@brstr
::#BFILE: (
::#BFILE: set "@bs="
::#BFILE: for %%f in (!@F!) do (
::#BFILE: set /a "@bk=%%f_!@bo!"
::#BFILE: set /a "@bo+=1"
::#BFILE: for /l %%k in (1,1,255) do (
::#BFILE: set /a "@bx=@bo+%%k-1"
::#BFILE: if %%k LEQ !@bk! for %%c in (!@bx!) do for %%d in (!%%f_%%c!) do set "@bs=!@bs!!@C%%d:~1!"
::#BFILE: )
::#BFILE: set /a "@bo+=255"
::#BFILE: )
::#BFILE: exit /b 0
::#BFILE: )
::#BFILE: :@bwreal
::#BFILE: (
::#BFILE: for %%f in (!@F!) do for /l %%k in (1,1,16) do (
::#BFILE: set "@ch="
::#BFILE: if defined @bs set "@ch=!@bs:~0,1!"
::#BFILE: if defined @bs set "@bs=!@bs:~1!"
::#BFILE: set "@bv=0"
::#BFILE: if "!@ch!"=="-" set "@bv=45"
::#BFILE: if "!@ch!"==":" set "@bv=58"
::#BFILE: if not "!@ch!"=="" if !@bv!==0 set /a "@bv=48+!@ch!"
::#BFILE: set /a "%%f_!@bo!=@bv"
::#BFILE: set /a "@bo+=1"
::#BFILE: )
::#BFILE: exit /b 0
::#BFILE: )
::#BFILE: :@brreal
::#BFILE: (
::#BFILE: set "@bs="
::#BFILE: for %%f in (!@F!) do for /l %%k in (1,1,16) do (
::#BFILE: for %%c in (!@bo!) do set "@bv=!%%f_%%c!"
::#BFILE: if not "!@bv!"=="0" if defined @bv for %%c in (!@bv!) do set "@bs=!@bs!!@C%%c:~1!"
::#BFILE: set /a "@bo+=1"
::#BFILE: )
::#BFILE: if not defined @bs set "@bs=0:0"
::#BFILE: exit /b 0
::#BFILE: )
::#CRT: :@crtinit
::#CRT: (
::#CRT: for /f %%a in ('echo prompt $E^| %SystemRoot%\System32\cmd.exe') do set "@ESC=%%a"
::#CRT: set "@CM0=30"
::#CRT: set "@CM1=34"
::#CRT: set "@CM2=32"
::#CRT: set "@CM3=36"
::#CRT: set "@CM4=31"
::#CRT: set "@CM5=35"
::#CRT: set "@CM6=33"
::#CRT: set "@CM7=37"
::#CRT: set "@CM8=90"
::#CRT: set "@CM9=94"
::#CRT: set "@CM10=92"
::#CRT: set "@CM11=96"
::#CRT: set "@CM12=91"
::#CRT: set "@CM13=95"
::#CRT: set "@CM14=93"
::#CRT: set "@CM15=97"
::#CRT: exit /b 0
::#CRT: )
::#CRT: :@readkey
::#CRT: (
::#CRT: if defined OUT (
::#CRT: <nul set /p "=!OUT!"
::#CRT: set "OUT="
::#CRT: )
::#CRT: set "@ky="
::#CRT: for /f "skip=1 delims=" %%k in ('%SystemRoot%\System32\xcopy.exe /w "%~f0" "%~f0" 2^>nul') do if not defined @ky set "@ky=%%k"
::#CRT: set "@ch=!@ky:~-1!"
::#CRT: if not defined @ky set "@ch= "
::#CRT: set "@rd="
::#CRT: if "!@ch!"=="" set "@rd=0"
::#CRT: if "!@ch!"==" " set "@rd=32"
::#CRT: if "!@ch!"=="!@B!" set "@rd=33"
::#CRT: if "!@ch!"=="!@Q!" set "@rd=34"
::#CRT: if "!@ch!"==":" set "@rd=58"
::#CRT: if "!@ch!"==";" set "@rd=59"
::#CRT: if "!@ch!"=="=" set "@rd=61"
::#CRT: if "!@ch!"=="!@CA!" set "@rd=94"
::#CRT: if "!@ch!"=="!@LF!" set "@rd=10"
::#CRT: if not defined @rd for /f "delims=" %%# in ("!@ch!") do set "@rd=!@O%%#!"
::#CRT: if not defined @rd set "@rd=63"
::#CRT: if !@rd! GEQ 65 if !@rd! LEQ 90 for %%# in (!@rd!) do if not "!@ch!"=="!@C%%#:~1!" set /a "@rd+=32"
::#CRT: exit /b 0
::#CRT: )
rem ---------------------------------------------------------------------------
rem Powers of ten for the real-number runtime
::@T0:1
::@T1:10
::@T2:100
::@T3:1000
::@T4:10000
::@T5:100000
::@T6:1000000
::@T7:10000000
::@T8:100000000
::@T9:1000000000
rem ---------------------------------------------------------------------------
rem Character tables: ::@C<code>:.<char>  and  ::@O<char>:<code>
rem (copied into every generated program; loaded by pc.bat itself too)
rem ---------------------------------------------------------------------------
::@C9:.	
::@C32:. 
::@C33:.!
::@C34:."
::@C35:.#
::@C36:.$
::@C37:.%
::@C38:.&
::@C39:.'
::@C40:.(
::@C41:.)
::@C42:.*
::@C43:.+
::@C44:.,
::@C45:.-
::@C46:..
::@C47:./
::@C48:.0
::@C49:.1
::@C50:.2
::@C51:.3
::@C52:.4
::@C53:.5
::@C54:.6
::@C55:.7
::@C56:.8
::@C57:.9
::@C58:.:
::@C59:.;
::@C60:.<
::@C61:.=
::@C62:.>
::@C63:.?
::@C64:.@
::@C65:.A
::@C66:.B
::@C67:.C
::@C68:.D
::@C69:.E
::@C70:.F
::@C71:.G
::@C72:.H
::@C73:.I
::@C74:.J
::@C75:.K
::@C76:.L
::@C77:.M
::@C78:.N
::@C79:.O
::@C80:.P
::@C81:.Q
::@C82:.R
::@C83:.S
::@C84:.T
::@C85:.U
::@C86:.V
::@C87:.W
::@C88:.X
::@C89:.Y
::@C90:.Z
::@C91:.[
::@C92:.\
::@C93:.]
::@C94:.^
::@C95:._
::@C96:.`
::@C97:.a
::@C98:.b
::@C99:.c
::@C100:.d
::@C101:.e
::@C102:.f
::@C103:.g
::@C104:.h
::@C105:.i
::@C106:.j
::@C107:.k
::@C108:.l
::@C109:.m
::@C110:.n
::@C111:.o
::@C112:.p
::@C113:.q
::@C114:.r
::@C115:.s
::@C116:.t
::@C117:.u
::@C118:.v
::@C119:.w
::@C120:.x
::@C121:.y
::@C122:.z
::@C123:.{
::@C124:.|
::@C125:.}
::@C126:.~
::@O#:35
::@O$:36
::@O%:37
::@O&:38
::@O':39
::@O(:40
::@O):41
::@O*:42
::@O+:43
::@O,:44
::@O-:45
::@O.:46
::@O/:47
::@O0:48
::@O1:49
::@O2:50
::@O3:51
::@O4:52
::@O5:53
::@O6:54
::@O7:55
::@O8:56
::@O9:57
::@O<:60
::@O>:62
::@O?:63
::@O@:64
::@OA:65
::@OB:66
::@OC:67
::@OD:68
::@OE:69
::@OF:70
::@OG:71
::@OH:72
::@OI:73
::@OJ:74
::@OK:75
::@OL:76
::@OM:77
::@ON:78
::@OO:79
::@OP:80
::@OQ:81
::@OR:82
::@OS:83
::@OT:84
::@OU:85
::@OV:86
::@OW:87
::@OX:88
::@OY:89
::@OZ:90
::@O[:91
::@O\:92
::@O]:93
::@O_:95
::@O`:96
::@O{:123
::@O|:124
::@O}:125
::@O~:126
::@O	:9
::@H0:00
::@H1:01
::@H2:02
::@H3:03
::@H4:04
::@H5:05
::@H6:06
::@H7:07
::@H8:08
::@H9:09
::@H10:0a
::@H11:0b
::@H12:0c
::@H13:0d
::@H14:0e
::@H15:0f
::@H16:10
::@H17:11
::@H18:12
::@H19:13
::@H20:14
::@H21:15
::@H22:16
::@H23:17
::@H24:18
::@H25:19
::@H26:1a
::@H27:1b
::@H28:1c
::@H29:1d
::@H30:1e
::@H31:1f
::@H32:20
::@H33:21
::@H34:22
::@H35:23
::@H36:24
::@H37:25
::@H38:26
::@H39:27
::@H40:28
::@H41:29
::@H42:2a
::@H43:2b
::@H44:2c
::@H45:2d
::@H46:2e
::@H47:2f
::@H48:30
::@H49:31
::@H50:32
::@H51:33
::@H52:34
::@H53:35
::@H54:36
::@H55:37
::@H56:38
::@H57:39
::@H58:3a
::@H59:3b
::@H60:3c
::@H61:3d
::@H62:3e
::@H63:3f
::@H64:40
::@H65:41
::@H66:42
::@H67:43
::@H68:44
::@H69:45
::@H70:46
::@H71:47
::@H72:48
::@H73:49
::@H74:4a
::@H75:4b
::@H76:4c
::@H77:4d
::@H78:4e
::@H79:4f
::@H80:50
::@H81:51
::@H82:52
::@H83:53
::@H84:54
::@H85:55
::@H86:56
::@H87:57
::@H88:58
::@H89:59
::@H90:5a
::@H91:5b
::@H92:5c
::@H93:5d
::@H94:5e
::@H95:5f
::@H96:60
::@H97:61
::@H98:62
::@H99:63
::@H100:64
::@H101:65
::@H102:66
::@H103:67
::@H104:68
::@H105:69
::@H106:6a
::@H107:6b
::@H108:6c
::@H109:6d
::@H110:6e
::@H111:6f
::@H112:70
::@H113:71
::@H114:72
::@H115:73
::@H116:74
::@H117:75
::@H118:76
::@H119:77
::@H120:78
::@H121:79
::@H122:7a
::@H123:7b
::@H124:7c
::@H125:7d
::@H126:7e
::@H127:7f
::@H128:80
::@H129:81
::@H130:82
::@H131:83
::@H132:84
::@H133:85
::@H134:86
::@H135:87
::@H136:88
::@H137:89
::@H138:8a
::@H139:8b
::@H140:8c
::@H141:8d
::@H142:8e
::@H143:8f
::@H144:90
::@H145:91
::@H146:92
::@H147:93
::@H148:94
::@H149:95
::@H150:96
::@H151:97
::@H152:98
::@H153:99
::@H154:9a
::@H155:9b
::@H156:9c
::@H157:9d
::@H158:9e
::@H159:9f
::@H160:a0
::@H161:a1
::@H162:a2
::@H163:a3
::@H164:a4
::@H165:a5
::@H166:a6
::@H167:a7
::@H168:a8
::@H169:a9
::@H170:aa
::@H171:ab
::@H172:ac
::@H173:ad
::@H174:ae
::@H175:af
::@H176:b0
::@H177:b1
::@H178:b2
::@H179:b3
::@H180:b4
::@H181:b5
::@H182:b6
::@H183:b7
::@H184:b8
::@H185:b9
::@H186:ba
::@H187:bb
::@H188:bc
::@H189:bd
::@H190:be
::@H191:bf
::@H192:c0
::@H193:c1
::@H194:c2
::@H195:c3
::@H196:c4
::@H197:c5
::@H198:c6
::@H199:c7
::@H200:c8
::@H201:c9
::@H202:ca
::@H203:cb
::@H204:cc
::@H205:cd
::@H206:ce
::@H207:cf
::@H208:d0
::@H209:d1
::@H210:d2
::@H211:d3
::@H212:d4
::@H213:d5
::@H214:d6
::@H215:d7
::@H216:d8
::@H217:d9
::@H218:da
::@H219:db
::@H220:dc
::@H221:dd
::@H222:de
::@H223:df
::@H224:e0
::@H225:e1
::@H226:e2
::@H227:e3
::@H228:e4
::@H229:e5
::@H230:e6
::@H231:e7
::@H232:e8
::@H233:e9
::@H234:ea
::@H235:eb
::@H236:ec
::@H237:ed
::@H238:ee
::@H239:ef
::@H240:f0
::@H241:f1
::@H242:f2
::@H243:f3
::@H244:f4
::@H245:f5
::@H246:f6
::@H247:f7
::@H248:f8
::@H249:f9
::@H250:fa
::@H251:fb
::@H252:fc
::@H253:fd
::@H254:fe
::@H255:ff
