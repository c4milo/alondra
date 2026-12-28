# Tests of Starlark 'bool'

load("verify.star", "verify")

# truth
verify.true(True)
verify.true(not False)
verify.true(not not True)
verify.true(not not 1 >= 1)

# precedence of not
verify.true(not not 2 > 1)
# verify.true(not (not 2) > 1)   # TODO(adonovan): fix: gives error for False > 1.
# verify.true(not ((not 2) > 1)) # TODO(adonovan): fix
# verify.true(not ((not (not 2)) > 1)) # TODO(adonovan): fix
# verify.true(not not not (2 > 1))

# bool conversion
verify.eq(
    [bool(), bool(1), bool(0), bool("hello"), bool("")],
    [False, True, False, True, False],
)

# comparison
verify.true(None == None)
verify.true(None != False)
verify.true(None != True)
verify.eq(1 == 1, True)
verify.eq(1 == 2, False)
verify.true(False == False)
verify.true(True == True)

# ordered comparison
verify.true(False < True)
verify.true(False <= True)
verify.true(False <= False)
verify.true(True > False)
verify.true(True >= False)
verify.true(True >= True)

# conditional expression
verify.eq(1 if 3 > 2 else 0, 1)
verify.eq(1 if "foo" else 0, 1)
verify.eq(1 if "" else 0, 0)

# short-circuit evaluation of 'and' and 'or':
# 'or' yields the first true operand, or the last if all are false.
verify.eq(0 or "" or [] or 0, 0)
verify.eq(0 or "" or [] or 123 or 1 // 0, 123)
verify.fails(lambda : 0 or "" or [] or 0 or 1 // 0, "division by zero")

# 'and' yields the first false operand, or the last if all are true.
verify.eq(1 and "a" and [1] and 123, 123)
verify.eq(1 and "a" and [1] and 0 and 1 // 0, 0)
verify.fails(lambda : 1 and "a" and [1] and 123 and 1 // 0, "division by zero")

# Built-ins that want a bool want an actual bool, not a truth value.
# See github.com/bazelbuild/starlark/issues/30
verify.eq(''.splitlines(True), [])
verify.fails(lambda: ''.splitlines(1), 'got int, want bool')
verify.fails(lambda: ''.splitlines("hello"), 'got string, want bool')
verify.fails(lambda: ''.splitlines(0.0), 'got float, want bool')
