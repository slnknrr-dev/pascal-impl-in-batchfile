program GotoDemo;
label 10, 20;
var i: integer;
begin
  i := 0;
10:
  i := i + 1;
  if i < 5 then goto 10;
  writeln('i = ', i);
  goto 20;
  writeln('skipped');
20:
  writeln('done');
end.
