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
call :lex
if not !ERR!==0 exit /b 1
if "!PC_MODE!"=="tokens" (
  for /l %%T in (1,1,!nt!) do echo(!TL%%T! !TK%%T! [!TV%%T!]
  exit /b 0
)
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
for %%W in (and array begin case const div do downto else end file for function goto if in label mod nil not of or packed procedure program record repeat set then to type until var while with xor shl shr uses) do set "KW_%%W=%%W"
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
set /a nt=0, st=0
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
        if "!c!"=="}" set st=0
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
        ) else if "!c!"=="{" (set st=1) else if "!c2!"=="(*" (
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
