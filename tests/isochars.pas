program IsoChars;
var ch: char;
    lines, chars, spaces: integer;
begin
  lines := 0; chars := 0; spaces := 0;
  while not eof do
  begin
    while not eoln do
    begin
      read(ch);
      chars := chars + 1;
      if ch = ' ' then spaces := spaces + 1;
    end;
    readln;
    lines := lines + 1;
  end;
  writeln(lines, ' lines, ', chars, ' chars, ', spaces, ' spaces');
end.
