# A function cannot call itself, directly or through another function. There is also no `while`, so each run ends.

def factorial(n):
    return 1 if n < 2 else n * factorial(n - 1)

factorial(5)
#> core/failures/recursion.star:4:41: function factorial called recursively
#>   core/failures/recursion.star:4:41: in factorial
#>   core/failures/recursion.star:6:10: in <toplevel>
