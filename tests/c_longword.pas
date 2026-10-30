program LongestWord;
var s, w, best: string;
    i: integer;
begin
  s := 'the quick brown fox jumped over extraordinary lazy dogs';
  w := ''; best := '';
  for i := 1 to length(s) + 1 do
    if (i > length(s)) or (s[i] = ' ') then
    begin
      if length(w) > length(best) then best := w;
      w := '';
    end
    else w := w + s[i];
  writeln('Longest: ', best, ' (', length(best), ')');
end.
