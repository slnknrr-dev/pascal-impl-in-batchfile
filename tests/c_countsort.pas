program CountChars;
var cnt: array['a'..'z'] of integer;
    s: string;
    c: char;
    i: integer;
begin
  for c := 'a' to 'z' do cnt[c] := 0;
  s := 'hello world programming';
  for i := 1 to length(s) do
    if s[i] in ['a'..'z'] then cnt[s[i]] := cnt[s[i]] + 1;
  for c := 'a' to 'z' do
    if cnt[c] > 1 then write(c, '=', cnt[c], ' ');
  writeln;
end.
