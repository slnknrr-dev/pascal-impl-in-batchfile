program Bank;
type
  TAccount = record
    owner: string;
    balance: real;
  end;

procedure Deposit(var acc: TAccount; amount: real);
begin
  acc.balance := acc.balance + amount;
end;

function Withdraw(var acc: TAccount; amount: real): boolean;
begin
  if amount > acc.balance then Withdraw := false
  else
  begin
    acc.balance := acc.balance - amount;
    Withdraw := true;
  end;
end;

procedure Show(const acc: TAccount);
begin
  writeln(acc.owner, ': ', acc.balance:0:2);
end;

var a: TAccount;
begin
  a.owner := 'Alice';
  a.balance := 100;
  Deposit(a, 50.25);
  Show(a);
  if Withdraw(a, 500) then writeln('ok') else writeln('insufficient funds');
  if Withdraw(a, 30.5) then writeln('ok');
  Show(a);
end.
