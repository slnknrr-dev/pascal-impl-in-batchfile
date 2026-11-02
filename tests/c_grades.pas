program GradeBook;
{ A longer, menu-driven program: records, arrays, sorting, searching,
  string handling, real arithmetic and formatted output. }
const
  MaxStudents = 10;
  Subjects = 3;
type
  TName = string[20];
  TStudent = record
    name: TName;
    marks: array[1..Subjects] of integer;
    average: real;
  end;
  TClass = array[1..MaxStudents] of TStudent;
var
  cls: TClass;
  count: integer;
  choice: integer;
  done: boolean;

function Average(const s: TStudent): real;
var i, sum: integer;
begin
  sum := 0;
  for i := 1 to Subjects do sum := sum + s.marks[i];
  Average := sum / Subjects;
end;

function Grade(avg: real): char;
begin
  if avg >= 90 then Grade := 'A'
  else if avg >= 75 then Grade := 'B'
  else if avg >= 60 then Grade := 'C'
  else Grade := 'F';
end;

procedure AddStudent(name: TName; m1, m2, m3: integer);
begin
  if count >= MaxStudents then
  begin
    writeln('Class is full');
    exit;
  end;
  inc(count);
  with cls[count] do
  begin
    marks[1] := m1;
    marks[2] := m2;
    marks[3] := m3;
  end;
  cls[count].name := name;
  cls[count].average := Average(cls[count]);
end;

procedure PrintAll;
var i, j: integer;
begin
  writeln('No  Name        M1  M2  M3    Avg  G');
  for i := 1 to count do
  begin
    write(i:2, '  ', cls[i].name);
    for j := length(cls[i].name) to 10 do write(' ');
    for j := 1 to Subjects do write(cls[i].marks[j]:4);
    writeln(cls[i].average:7:2, '  ', Grade(cls[i].average));
  end;
end;

procedure SortByAverage;
var i, j: integer;
    t: TStudent;
begin
  for i := 1 to count - 1 do
    for j := i + 1 to count do
      if cls[j].average > cls[i].average then
      begin
        t := cls[i];
        cls[i] := cls[j];
        cls[j] := t;
      end;
end;

function FindStudent(name: string): integer;
var i: integer;
begin
  FindStudent := 0;
  for i := 1 to count do
    if uppercase(cls[i].name) = uppercase(name) then
    begin
      FindStudent := i;
      exit;
    end;
end;

procedure Stats;
var i: integer;
    best, worst: real;
    total: real;
begin
  best := -1; worst := 101; total := 0;
  for i := 1 to count do
  begin
    total := total + cls[i].average;
    if cls[i].average > best then best := cls[i].average;
    if cls[i].average < worst then worst := cls[i].average;
  end;
  writeln('Class average: ', total / count:0:2);
  writeln('Best: ', best:0:2, '  Worst: ', worst:0:2);
end;

var
  who: string;
  k: integer;
begin
  count := 0;
  AddStudent('Alice', 95, 88, 92);
  AddStudent('Bob', 72, 65, 80);
  AddStudent('Charlie', 55, 61, 48);
  AddStudent('Diana', 85, 91, 78);
  done := false;
  repeat
    readln(choice);
    case choice of
      1: PrintAll;
      2: begin
           SortByAverage;
           writeln('Sorted.');
         end;
      3: begin
           readln(who);
           k := FindStudent(who);
           if k = 0 then writeln(who, ' not found')
           else writeln(who, ' is #', k, ' with ', cls[k].average:0:1);
         end;
      4: Stats;
      0: done := true;
    else
      writeln('Unknown choice ', choice);
    end;
  until done;
  writeln('Bye');
end.
