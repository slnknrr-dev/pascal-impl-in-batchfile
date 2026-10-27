program EnumNames;
type Day = (Mon, Tue, Wed, Thu, Fri, Sat, Sun);
var d: Day;
begin
  for d := Mon to Sun do
    if d in [Sat, Sun] then writeln(d, ' weekend')
    else write(d, ' ');
  writeln(ord(Wed), ' ', succ(Mon), ' ', pred(Sun));
  d := Fri;
  writeln(low(Day), ' ', high(Day), ' ', d);
end.
