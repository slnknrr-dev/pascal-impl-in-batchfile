program Palindromes;

function IsPalindrome(s: string): boolean;
var i, n: integer;
begin
  n := length(s);
  IsPalindrome := true;
  for i := 1 to n div 2 do
    if s[i] <> s[n - i + 1] then
    begin
      IsPalindrome := false;
      exit;
    end;
end;

function Reverse(s: string): string;
var r: string;
    i: integer;
begin
  r := '';
  for i := length(s) downto 1 do r := r + s[i];
  Reverse := r;
end;

begin
  writeln(IsPalindrome('racecar'));
  writeln(IsPalindrome('hello'));
  writeln(Reverse('Pascal'));
  if IsPalindrome('abba') then writeln('abba is a palindrome');
end.
