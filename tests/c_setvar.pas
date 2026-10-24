program SetVars;
var s: set of char;
    c: char;
    digits: set of 0..9;
    i: integer;
begin
  s := ['a', 'e', 'i', 'o', 'u'];
  for c := 'a' to 'j' do
    if c in s then write(c);
  writeln;
  digits := [];
  for i := 0 to 9 do
    if odd(i) then digits := digits + [i];
  for i := 0 to 9 do
    if i in digits then write(i);
  writeln;
end.
