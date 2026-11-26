program RealZero;
var f, g: real;
    whole: boolean;
begin
  f := 2;
  writeln(frac(f) = 0, ' ', frac(2.5) = 0.5);
  whole := (frac(f) = 0) and (f > 0);
  writeln(whole);
  g := -0.0;
  writeln(g = 0, ' ', g < 0, ' ', -g = 0, ' ', -g:0:1);
  g := f - 2;
  writeln(g = 0, ' ', g >= 0, ' ', g <= 0, ' ', 0 - g = g);
end.
