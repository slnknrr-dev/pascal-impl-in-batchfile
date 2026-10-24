program WordCount;
var s: string;
    i, words: integer;
    inWord: boolean;
begin
  s := '  Pascal   is a   nice language ';
  words := 0;
  inWord := false;
  for i := 1 to length(s) do
    if s[i] = ' ' then inWord := false
    else if not inWord then
    begin
      inWord := true;
      words := words + 1;
    end;
  writeln('Words: ', words);
end.
