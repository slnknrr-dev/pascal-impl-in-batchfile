program Caesar;

function Encrypt(s: string; key: integer): string;
var i: integer;
    r: string;
    c: char;
begin
  r := s;
  for i := 1 to length(s) do
  begin
    c := s[i];
    if c in ['a'..'z'] then
      r[i] := chr((ord(c) - ord('a') + key) mod 26 + ord('a'))
    else if c in ['A'..'Z'] then
      r[i] := chr((ord(c) - ord('A') + key) mod 26 + ord('A'));
  end;
  Encrypt := r;
end;

var msg, enc: string;
begin
  msg := 'Hello, World!';
  enc := Encrypt(msg, 3);
  writeln(enc);
  writeln(Encrypt(enc, 23));
end.
