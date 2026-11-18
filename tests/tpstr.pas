program TpStrings;
var s: string[5];
    t: string;
    n: integer;
begin
  s := 'abcdefgh';
  writeln(s, ' ', length(s));
  t := 'hello';
  n := ord(t[0]);
  writeln(n);
  s := t + ' world';
  writeln('[', s, ']');
  s := '';
  writeln('[', s, ']');
end.
