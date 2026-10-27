program CharLoops;
var c: char;
    s: string;
    i: integer;
begin
  s := '';
  for c := 'z' downto 'u' do s := s + c;
  writeln(s);
  c := 'A';
  for i := 1 to 5 do
  begin
    write(c:3);
    c := succ(c);
  end;
  writeln;
  writeln(ord('0'), ' ', chr(65), chr(66), ' ', ord(true), ' ', ord(false));
  s := 'MiXeD CaSe';
  for i := 1 to length(s) do
    if s[i] in ['A'..'Z'] then s[i] := chr(ord(s[i]) + 32);
  writeln(s);
end.
