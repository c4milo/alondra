# Tests of Starlark recursion and while statement.

# This is a "chunked" file: each "---" effectively starts a new file.

# option:recursion

load("verify.star", "verify")

def fib(n):
	if n <= 1:
		return 1
	return fib(n-1) + fib(n-2)

verify.eq(fib(5), 8)

def runaway():
	return runaway()

# Runaway recursion should not overflow the Go stack (#617).
# The interpreter imposes a limit long before then.
verify.fails(runaway, "Starlark stack overflow")