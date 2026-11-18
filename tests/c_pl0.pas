program PL0(input, output);
{ A small PL/0 compiler and interpreter in classic ISO Pascal style:
  alfa identifiers, a symbol set type, character input with eoln/eof,
  code generation into an array of records, a stack machine with static
  links, and an error exit through a non-local goto. }
label 99;
const
  norw = 13;      { reserved words }
  txmax = 50;     { identifier table }
  nmax = 9;       { digits in a number }
  al = 10;        { identifier length }
  amax = 32767;
  levmax = 3;
  cxmax = 300;    { code array }
type
  symbol = (nul, ident, number, plus, minus, times, slash, oddsym,
            eql, neq, lss, leq, gtr, geq, lparen, rparen, comma,
            semicolon, period, becomes, beginsym, endsym, ifsym,
            thensym, whilesym, dosym, callsym, constsym, varsym,
            procsym, writesym);
  alfa = packed array[1..al] of char;
  objekt = (constant, variable, prozedure);
  symset = set of symbol;
  fct = (lit, opr, lod, sto, cal, int, jmp, jpc);
  instruction = record
    f: fct;
    l: 0..levmax;
    a: 0..amax
  end;
var
  ch: char;
  sym: symbol;
  id: alfa;
  num: integer;
  kk: integer;
  cx: integer;
  a: alfa;
  code: array[0..cxmax] of instruction;
  word: array[1..norw] of alfa;
  wsym: array[1..norw] of symbol;
  ssym: array[char] of symbol;
  declbegsys, statbegsys, facbegsys: symset;
  table: array[0..txmax] of record
    name: alfa;
    kind: objekt;
    val, level, adr: integer
  end;

procedure error(n: integer);
begin
  writeln('error ', n, ' near ', id);
  goto 99;
end;

procedure getch;
begin
  if eof then ch := '.'
  else if eoln then
  begin
    readln;
    ch := ' ';
  end
  else read(ch);
end;

procedure getsym;
var i, j, k: integer;
begin
  while ch = ' ' do getch;
  if ch in ['a'..'z'] then
  begin
    k := 0;
    repeat
      if k < al then
      begin
        k := k + 1;
        a[k] := ch;
      end;
      getch;
    until not (ch in ['a'..'z', '0'..'9']);
    if k >= kk then kk := k
    else
      repeat
        a[kk] := ' ';
        kk := kk - 1;
      until kk = k;
    id := a;
    i := 1;
    j := 0;
    while (i <= norw) and (j = 0) do
      if word[i] = id then j := i else i := i + 1;
    if j > 0 then sym := wsym[j] else sym := ident;
  end
  else if ch in ['0'..'9'] then
  begin
    k := 0;
    num := 0;
    sym := number;
    repeat
      num := 10 * num + (ord(ch) - ord('0'));
      k := k + 1;
      getch;
    until not (ch in ['0'..'9']);
    if k > nmax then error(30);
  end
  else if ch = ':' then
  begin
    getch;
    if ch = '=' then
    begin
      sym := becomes;
      getch;
    end
    else sym := nul;
  end
  else if ch = '<' then
  begin
    getch;
    if ch = '=' then
    begin
      sym := leq;
      getch;
    end
    else sym := lss;
  end
  else if ch = '>' then
  begin
    getch;
    if ch = '=' then
    begin
      sym := geq;
      getch;
    end
    else sym := gtr;
  end
  else
  begin
    sym := ssym[ch];
    getch;
  end;
end;

procedure gen(x: fct; y, z: integer);
begin
  if cx > cxmax then error(25);
  with code[cx] do
  begin
    f := x;
    l := y;
    a := z;
  end;
  cx := cx + 1;
end;

procedure block(lev, tx: integer);
var dx, tx0, cx0: integer;

  procedure enter(k: objekt);
  begin
    tx := tx + 1;
    with table[tx] do
    begin
      name := id;
      kind := k;
      if k = constant then val := num
      else if k = variable then
      begin
        level := lev;
        adr := dx;
        dx := dx + 1;
      end
      else level := lev;
    end;
  end;

  function position(id: alfa): integer;
  var i: integer;
  begin
    table[0].name := id;
    i := tx;
    while table[i].name <> id do i := i - 1;
    position := i;
  end;

  procedure constdeclaration;
  begin
    if sym <> ident then error(4);
    getsym;
    if sym <> eql then error(3);
    getsym;
    if sym <> number then error(2);
    enter(constant);
    getsym;
  end;

  procedure vardeclaration;
  begin
    if sym <> ident then error(4);
    enter(variable);
    getsym;
  end;

  procedure statement;
  var i, cx1, cx2: integer;

    procedure expression;
    var addop: symbol;

      procedure term;
      var mulop: symbol;

        procedure factor;
        var i: integer;
        begin
          if sym = ident then
          begin
            i := position(id);
            if i = 0 then error(11);
            with table[i] do
              case kind of
                constant: gen(lit, 0, val);
                variable: gen(lod, lev - level, adr);
                prozedure: error(21);
              end;
            getsym;
          end
          else if sym = number then
          begin
            gen(lit, 0, num);
            getsym;
          end
          else if sym = lparen then
          begin
            getsym;
            expression;
            if sym <> rparen then error(22);
            getsym;
          end
          else error(23);
        end;

      begin { term }
        factor;
        while sym in [times, slash] do
        begin
          mulop := sym;
          getsym;
          factor;
          if mulop = times then gen(opr, 0, 4) else gen(opr, 0, 5);
        end;
      end;

    begin { expression }
      if sym in [plus, minus] then
      begin
        addop := sym;
        getsym;
        term;
        if addop = minus then gen(opr, 0, 1);
      end
      else term;
      while sym in [plus, minus] do
      begin
        addop := sym;
        getsym;
        term;
        if addop = plus then gen(opr, 0, 2) else gen(opr, 0, 3);
      end;
    end;

    procedure condition;
    var relop: symbol;
    begin
      if sym = oddsym then
      begin
        getsym;
        expression;
        gen(opr, 0, 6);
      end
      else
      begin
        expression;
        if not (sym in [eql, neq, lss, leq, gtr, geq]) then error(20);
        relop := sym;
        getsym;
        expression;
        case relop of
          eql: gen(opr, 0, 8);
          neq: gen(opr, 0, 9);
          lss: gen(opr, 0, 10);
          geq: gen(opr, 0, 11);
          gtr: gen(opr, 0, 12);
          leq: gen(opr, 0, 13);
        end;
      end;
    end;

  begin { statement }
    if sym = ident then
    begin
      i := position(id);
      if i = 0 then error(11)
      else if table[i].kind <> variable then error(12);
      getsym;
      if sym <> becomes then error(13);
      getsym;
      expression;
      with table[i] do gen(sto, lev - level, adr);
    end
    else if sym = callsym then
    begin
      getsym;
      if sym <> ident then error(14);
      i := position(id);
      if i = 0 then error(11);
      with table[i] do
        if kind = prozedure then gen(cal, lev - level, adr)
        else error(15);
      getsym;
    end
    else if sym = writesym then
    begin
      getsym;
      expression;
      gen(opr, 0, 14);
    end
    else if sym = beginsym then
    begin
      getsym;
      statement;
      while sym = semicolon do
      begin
        getsym;
        statement;
      end;
      if sym <> endsym then error(17);
      getsym;
    end
    else if sym = ifsym then
    begin
      getsym;
      condition;
      if sym <> thensym then error(16);
      getsym;
      cx1 := cx;
      gen(jpc, 0, 0);
      statement;
      code[cx1].a := cx;
    end
    else if sym = whilesym then
    begin
      cx1 := cx;
      getsym;
      condition;
      cx2 := cx;
      gen(jpc, 0, 0);
      if sym <> dosym then error(18);
      getsym;
      statement;
      gen(jmp, 0, cx1);
      code[cx2].a := cx;
    end;
  end;

begin { block }
  dx := 3;
  tx0 := tx;
  table[tx].adr := cx;
  gen(jmp, 0, 0);
  if lev > levmax then error(32);
  if sym = constsym then
  begin
    getsym;
    constdeclaration;
    while sym = comma do
    begin
      getsym;
      constdeclaration;
    end;
    if sym <> semicolon then error(5);
    getsym;
  end;
  if sym = varsym then
  begin
    getsym;
    vardeclaration;
    while sym = comma do
    begin
      getsym;
      vardeclaration;
    end;
    if sym <> semicolon then error(5);
    getsym;
  end;
  while sym = procsym do
  begin
    getsym;
    if sym <> ident then error(4);
    enter(prozedure);
    getsym;
    if sym <> semicolon then error(5);
    getsym;
    block(lev + 1, tx);
    if sym <> semicolon then error(5);
    getsym;
  end;
  code[table[tx0].adr].a := cx;
  table[tx0].adr := cx;
  cx0 := cx;
  gen(int, 0, dx);
  statement;
  gen(opr, 0, 0);
end;

procedure interpret;
const stacksize = 500;
var p, b, t: integer;
    i: instruction;
    s: array[1..stacksize] of integer;

  function base(l: integer): integer;
  var b1: integer;
  begin
    b1 := b;
    while l > 0 do
    begin
      b1 := s[b1];
      l := l - 1;
    end;
    base := b1;
  end;

begin
  t := 0; b := 1; p := 0;
  s[1] := 0; s[2] := 0; s[3] := 0;
  repeat
    i := code[p];
    p := p + 1;
    with i do
      case f of
        lit: begin t := t + 1; s[t] := a; end;
        opr:
          case a of
            0: begin t := b - 1; p := s[t + 3]; b := s[t + 2]; end;
            1: s[t] := -s[t];
            2: begin t := t - 1; s[t] := s[t] + s[t + 1]; end;
            3: begin t := t - 1; s[t] := s[t] - s[t + 1]; end;
            4: begin t := t - 1; s[t] := s[t] * s[t + 1]; end;
            5: begin t := t - 1; s[t] := s[t] div s[t + 1]; end;
            6: s[t] := ord(odd(s[t]));
            8: begin t := t - 1; s[t] := ord(s[t] = s[t + 1]); end;
            9: begin t := t - 1; s[t] := ord(s[t] <> s[t + 1]); end;
            10: begin t := t - 1; s[t] := ord(s[t] < s[t + 1]); end;
            11: begin t := t - 1; s[t] := ord(s[t] >= s[t + 1]); end;
            12: begin t := t - 1; s[t] := ord(s[t] > s[t + 1]); end;
            13: begin t := t - 1; s[t] := ord(s[t] <= s[t + 1]); end;
            14: begin writeln(s[t]); t := t - 1; end;
          end;
        lod: begin t := t + 1; s[t] := s[base(l) + a]; end;
        sto: begin s[base(l) + a] := s[t]; t := t - 1; end;
        cal: begin
               s[t + 1] := base(l);
               s[t + 2] := b;
               s[t + 3] := p;
               b := t + 1;
               p := a;
             end;
        int: t := t + a;
        jmp: p := a;
        jpc: begin if s[t] = 0 then p := a; t := t - 1; end;
      end;
  until p = 0;
end;

begin { main }
  for ch := chr(0) to chr(255) do ssym[ch] := nul;
  word[1] := 'begin';     word[2] := 'call';
  word[3] := 'const';     word[4] := 'do';
  word[5] := 'end';       word[6] := 'if';
  word[7] := 'odd';       word[8] := 'procedure';
  word[9] := 'then';      word[10] := 'var';
  word[11] := 'while';    word[12] := 'write';
  word[13] := 'zzzzzzzzzz';
  wsym[1] := beginsym;    wsym[2] := callsym;
  wsym[3] := constsym;    wsym[4] := dosym;
  wsym[5] := endsym;      wsym[6] := ifsym;
  wsym[7] := oddsym;      wsym[8] := procsym;
  wsym[9] := thensym;     wsym[10] := varsym;
  wsym[11] := whilesym;   wsym[12] := writesym;
  wsym[13] := nul;
  ssym['+'] := plus;      ssym['-'] := minus;
  ssym['*'] := times;     ssym['/'] := slash;
  ssym['('] := lparen;    ssym[')'] := rparen;
  ssym['='] := eql;       ssym[','] := comma;
  ssym['.'] := period;    ssym['#'] := neq;
  ssym[';'] := semicolon;
  declbegsys := [constsym, varsym, procsym];
  statbegsys := [beginsym, callsym, ifsym, whilesym];
  facbegsys := [ident, number, lparen];
  cx := 0;
  kk := al;
  ch := ' ';
  getsym;
  block(0, 0);
  if sym <> period then error(9);
  writeln('compiled');
  interpret;
99:
  writeln('end of PL/0');
end.
