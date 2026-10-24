program Students;
type
  TStudent = record
    name: string;
    grade: integer;
  end;
var
  s: array[1..4] of TStudent;
  i, j: integer;
  tmp: TStudent;
begin
  s[1].name := 'Alice'; s[1].grade := 85;
  s[2].name := 'Bob';   s[2].grade := 92;
  s[3].name := 'Carol'; s[3].grade := 78;
  s[4].name := 'Dave';  s[4].grade := 92;
  for i := 1 to 3 do
    for j := i + 1 to 4 do
      if s[j].grade > s[i].grade then
      begin
        tmp := s[i]; s[i] := s[j]; s[j] := tmp;
      end;
  for i := 1 to 4 do
    with s[i] do
      writeln(i, '. ', name, ' ', grade);
end.
