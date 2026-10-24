program Quadratic;
var a, b, c, d, x1, x2: real;
begin
  a := 1; b := -3; c := 2;
  d := b * b - 4 * a * c;
  if d < 0 then writeln('No real roots')
  else
  begin
    x1 := (-b + sqrt(d)) / (2 * a);
    x2 := (-b - sqrt(d)) / (2 * a);
    writeln('x1 = ', x1:0:3);
    writeln('x2 = ', x2:0:3);
  end;
end.
