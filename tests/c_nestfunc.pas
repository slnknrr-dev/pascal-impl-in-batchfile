program NestedFuncs;

function Outer(x: integer): integer;
var base: integer;

  function Inner(y: integer): integer;

    function Deep(z: integer): integer;
    begin
      Deep := z * base + x;
    end;

  begin
    Inner := Deep(y) + Deep(y + 1);
  end;

begin
  base := 10;
  Outer := Inner(x) + Inner(1);
end;

begin
  writeln(Outer(2));
  writeln(Outer(3));
end.
