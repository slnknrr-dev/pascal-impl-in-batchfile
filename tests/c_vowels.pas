program CountVowels;
var s: string;
    i, v, c: integer;
    ch: char;
begin
  s := 'The quick brown fox jumps over the lazy dog';
  v := 0; c := 0;
  for i := 1 to length(s) do
  begin
    ch := upcase(s[i]);
    case ch of
      'A', 'E', 'I', 'O', 'U': inc(v);
      'B'..'D', 'F'..'H', 'J'..'N', 'P'..'T', 'V'..'Z': inc(c);
    end;
  end;
  writeln('Vowels: ', v);
  writeln('Consonants: ', c);
end.
