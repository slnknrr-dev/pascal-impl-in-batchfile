program EmptyStrings;
var s, t: string;
    c: char;
begin
  s := '';
  writeln('[', copy(s, 1, 3), ']', length(s));
  t := s + 'x';
  writeln(t);
  if s < 'a' then writeln('empty is less');
  if '' = s then writeln('equal empty');
  s := 'abc';
  delete(s, 1, 3);
  writeln('[', s, ']');
  insert('xy', s, 1);
  writeln(s);
  s := 'q';
  s[1] := 'Z';
  writeln(s, ' ', uppercase(''), '|', lowercase('AbC'));
  t := '';
  c := 'k';
  t := t + c;
  writeln(t, length(t));
end.
