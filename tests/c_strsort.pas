program SortNames;
var names: array[1..5] of string;
    i, j: integer;
    t: string;
begin
  names[1] := 'pear'; names[2] := 'apple'; names[3] := 'Banana';
  names[4] := 'cherry'; names[5] := 'apricot';
  for i := 1 to 4 do
    for j := 1 to 5 - i do
      if names[j] > names[j + 1] then
      begin
        t := names[j]; names[j] := names[j + 1]; names[j + 1] := t;
      end;
  for i := 1 to 5 do writeln(names[i]);
end.
