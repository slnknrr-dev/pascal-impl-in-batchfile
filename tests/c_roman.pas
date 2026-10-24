program Roman;

function ToRoman(n: integer): string;
const
  vals: array[1..13] of integer = (1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1);
  syms: array[1..13] of string = ('M', 'CM', 'D', 'CD', 'C', 'XC', 'L', 'XL', 'X', 'IX', 'V', 'IV', 'I');
var i: integer;
    r: string;
begin
  r := '';
  for i := 1 to 13 do
    while n >= vals[i] do
    begin
      r := r + syms[i];
      n := n - vals[i];
    end;
  ToRoman := r;
end;

begin
  writeln(ToRoman(1994));
  writeln(ToRoman(2024));
  writeln(ToRoman(49));
end.
