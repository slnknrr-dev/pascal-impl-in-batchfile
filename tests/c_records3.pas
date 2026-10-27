program Inventory;
type
  TItem = record
    name: string;
    qty: integer;
    price: real;
  end;
  TStore = record
    items: array[1..3] of TItem;
    count: integer;
  end;
var store: TStore;
    i: integer;
    total: real;

procedure AddItem(var s: TStore; n: string; q: integer; p: real);
begin
  s.count := s.count + 1;
  s.items[s.count].name := n;
  s.items[s.count].qty := q;
  s.items[s.count].price := p;
end;

begin
  store.count := 0;
  AddItem(store, 'pen', 10, 1.5);
  AddItem(store, 'book', 2, 12.25);
  AddItem(store, 'bag', 1, 30);
  total := 0;
  for i := 1 to store.count do
    with store.items[i] do
    begin
      writeln(name:6, qty:4, price:8:2);
      total := total + qty * price;
    end;
  writeln('Total: ', total:0:2);
end.
