program ToBinary;

function Bin(n: integer): string;
var s: string;
begin
  s := '';
  if n = 0 then s := '0';
  while n > 0 do
  begin
    if n mod 2 = 1 then s := '1' + s else s := '0' + s;
    n := n div 2;
  end;
  Bin := s;
end;

function Hex(n: integer): string;
const digits = '0123456789ABCDEF';
var s: string;
begin
  s := '';
  repeat
    s := digits[n mod 16 + 1] + s;
    n := n div 16;
  until n = 0;
  Hex := s;
end;

var i: integer;
begin
  for i := 0 to 5 do writeln(i, ' = ', Bin(i));
  writeln(Bin(255), ' ', Hex(255), ' ', Hex(4096));
end.
