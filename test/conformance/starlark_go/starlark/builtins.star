# Tests of Starlark built-in functions
# option:set

load("verify.star", "verify")

# len
verify.eq(len([1, 2, 3]), 3)
verify.eq(len((1, 2, 3)), 3)
verify.eq(len({1: 2}), 1)
verify.fails(lambda: len(1), "int.*has no len")

# and, or
verify.eq(123 or "foo", 123)
verify.eq(0 or "foo", "foo")
verify.eq(123 and "foo", "foo")
verify.eq(0 and "foo", 0)
none = None
_1 = none and none[0]      # rhs is not evaluated
_2 = (not none) or none[0] # rhs is not evaluated

# abs
verify.eq(abs(2.0), 2.0)
verify.eq(abs(0.0), 0.0)
verify.eq(abs(-2.0), 2.0)
verify.eq(abs(2), 2)
verify.eq(abs(0), 0)
verify.eq(abs(-2), 2)
verify.eq(abs(float("inf")), float("inf"))
verify.eq(abs(float("-inf")), float("inf"))
verify.eq(abs(float("nan")), float("nan"))
verify.fails(lambda: abs("0"), "got string, want int or float")
maxint32 = (1 << 31) - 1
verify.eq(abs(+123 * maxint32), +123 * maxint32)
verify.eq(abs(-123 * maxint32), +123 * maxint32)

# any, all
verify.true(all([]))
verify.true(all([1, True, "foo"]))
verify.true(not all([1, True, ""]))
verify.true(not any([]))
verify.true(any([0, False, "foo"]))
verify.true(not any([0, False, ""]))

# in
verify.true(3 in [1, 2, 3])
verify.true(4 not in [1, 2, 3])
verify.true(3 in (1, 2, 3))
verify.true(4 not in (1, 2, 3))
verify.fails(lambda: 3 in "foo", "in.*requires string as left operand")
verify.true(123 in {123: ""})
verify.true(456 not in {123:""})
verify.fails(lambda: [] in {123: ""}, "unhashable type: list")

# sorted
verify.eq(sorted([42, 123, 3]), [3, 42, 123])
verify.eq(sorted([42, 123, 3], reverse=True), [123, 42, 3])
verify.eq(sorted(["wiz", "foo", "bar"]), ["bar", "foo", "wiz"])
verify.eq(sorted(["wiz", "foo", "bar"], reverse=True), ["wiz", "foo", "bar"])
verify.fails(lambda: sorted([1, 2, None, 3]), "NoneType < int not implemented")
verify.fails(lambda: sorted([1, "one"]), "string < int not implemented")
# custom key function
verify.eq(sorted(["two", "three", "four"], key=len),
          ["two", "four", "three"])
verify.eq(sorted(["two", "three", "four"], key=len, reverse=True),
          ["three", "four", "two"])
verify.eq(sorted([3, 1, 2], key=None), [1, 2, 3])
# sort is stable
pairs = [(4, 0), (3, 1), (4, 2), (2, 3), (3, 4), (1, 5), (2, 6), (3, 7)]
verify.eq(sorted(pairs, key=lambda x: x[0]),
          [(1, 5),
           (2, 3), (2, 6),
           (3, 1), (3, 4), (3, 7),
           (4, 0), (4, 2)])
verify.fails(lambda: sorted(1), 'sorted: for parameter iterable: got int, want iterable')

# reversed
verify.eq(reversed([1, 144, 81, 16]), [16, 81, 144, 1])

# set
verify.contains(set([1, 2, 3]), 1)
verify.true(4 not in set([1, 2, 3]))
verify.eq(len(set([1, 2, 3])), 3)
verify.eq(sorted([x for x in set([1, 2, 3])]), [1, 2, 3])

# dict
verify.eq(dict([(1, 2), (3, 4)]), {1: 2, 3: 4})
verify.eq(dict([(1, 2), (3, 4)], foo="bar"), {1: 2, 3: 4, "foo": "bar"})
verify.eq(dict({1:2, 3:4}), {1: 2, 3: 4})
verify.eq(dict({1:2, 3:4}.items()), {1: 2, 3: 4})

# range
verify.eq("range", type(range(10)))
verify.eq("range(10)", str(range(0, 10, 1)))
verify.eq("range(1, 10)", str(range(1, 10)))
verify.eq(range(0, 5, 10), range(0, 5, 11))
verify.eq("range(0, 10, -1)", str(range(0, 10, -1)))
verify.eq({range(10): 1}[range(0, 10)], 1)
verify.true(bool(range(1, 2)))
verify.true(not(range(2, 1))) # an empty range is false
verify.eq([x*x for x in range(5)], [0, 1, 4, 9, 16])
verify.eq(list(range(5)), [0, 1, 2, 3, 4])
verify.eq(list(range(-5)), [])
verify.eq(list(range(2, 5)), [2, 3, 4])
verify.eq(list(range(5, 2)), [])
verify.eq(list(range(-2, -5)), [])
verify.eq(list(range(-5, -2)), [-5, -4, -3])
verify.eq(list(range(2, 10, 3)), [2, 5, 8])
verify.eq(list(range(10, 2, -3)), [10, 7, 4])
verify.eq(list(range(-2, -10, -3)), [-2, -5, -8])
verify.eq(list(range(-10, -2, 3)), [-10, -7, -4])
verify.eq(list(range(10, 2, -1)), [10, 9, 8, 7, 6, 5, 4, 3])
verify.eq(list(range(5)[1:]), [1, 2, 3, 4])
verify.eq(len(range(5)[1:]), 4)
verify.eq(list(range(5)[:2]), [0, 1])
verify.eq(list(range(10)[1:]), [1, 2, 3, 4, 5, 6, 7, 8, 9])
verify.eq(list(range(10)[1:9:2]), [1, 3, 5, 7])
verify.eq(list(range(10)[1:10:2]), [1, 3, 5, 7, 9])
verify.eq(list(range(10)[1:11:2]), [1, 3, 5, 7, 9])
verify.eq(list(range(10)[::-2]), [9, 7, 5, 3, 1])
verify.eq(list(range(0, 10, 2)[::2]), [0, 4, 8])
verify.eq(list(range(0, 10, 2)[::-2]), [8, 4, 0])
# range() is limited by the width of the Go int type (int32 or int64).
verify.fails(lambda: range(1<<64), "range: a bound has more than 64 bits")
verify.eq(len(range(0x7fffffff)), 0x7fffffff) # O(1)
# Two ranges compare equal if they denote the same sequence:
verify.eq(range(0), range(2, 1, 3))       # []
verify.eq(range(0, 3, 2), range(0, 4, 2)) # [0, 2]
verify.ne(range(1, 10), range(2, 10))
verify.fails(lambda: range(0) < range(0), "range < range not implemented")
# <number> in <range>
verify.contains(range(3), 1)
verify.contains(range(3), 2.0)    # acts like 2
verify.fails(lambda: True in range(3), "requires integer.*not bool") # bools aren't numbers
verify.fails(lambda: "one" in range(10), "requires integer.*not string")
verify.true(4 not in range(4))
verify.true(1e15 not in range(4)) # too big for int32
verify.true(1e100 not in range(4)) # too big for int64
# https://github.com/google/starlark-go/issues/116
verify.fails(lambda: range(0, 0, 2)[:][0], "index 0 out of range: empty range")

# list
verify.eq(list("abc".elems()), ["a", "b", "c"])
verify.eq(sorted(list({"a": 1, "b": 2})), ['a', 'b'])

# min, max
verify.eq(min(5, -2, 1, 7, 3), -2)
verify.eq(max(5, -2, 1, 7, 3), 7)
verify.eq(min([5, -2, 1, 7, 3]), -2)
verify.eq(min("one", "two", "three", "four"), "four")
verify.eq(max("one", "two", "three", "four"), "two")
verify.fails(min, "min requires at least one positional argument")
verify.fails(lambda: min(1), "not iterable")
verify.fails(lambda: min([]), "empty")
verify.eq(min(5, -2, 1, 7, 3, key=lambda x: x*x), 1) # min absolute value
verify.eq(min(5, -2, 1, 7, 3, key=lambda x: -x), 7) # min negated value

# enumerate
verify.eq(enumerate("abc".elems()), [(0, "a"), (1, "b"), (2, "c")])
verify.eq(enumerate([False, True, None], 42), [(42, False), (43, True), (44, None)])

# zip
verify.eq(zip(), [])
verify.eq(zip([]), [])
verify.eq(zip([1, 2, 3]), [(1,), (2,), (3,)])
verify.eq(zip("".elems()), [])
verify.eq(zip("abc".elems(),
              list("def".elems()),
              "hijk".elems()),
          [("a", "d", "h"), ("b", "e", "i"), ("c", "f", "j")])
z1 = [1]
verify.eq(zip(z1), [(1,)])
z1.append(2)
verify.eq(zip(z1), [(1,), (2,)])
verify.fails(lambda: zip(z1, 1), "zip: argument #2 is not iterable: int")
z1.append(3)

# dir for builtin_function_or_method
verify.eq(dir(None), [])
verify.eq(dir({})[:3], ["clear", "get", "items"]) # etc
verify.eq(dir(1), [])
verify.eq(dir([])[:3], ["append", "clear", "extend"]) # etc

# built-in types can have attributes (methods) too.
myset = set([])
verify.eq(dir(myset), ["add", "clear", "difference", "discard", "intersection", "issubset", "issuperset", "pop", "remove", "symmetric_difference", "union", "update"])
verify.true(hasattr(myset, "union"))
verify.true(not hasattr(myset, "onion"))
verify.eq(str(getattr(myset, "union")), "<built-in method union of set value>")
verify.fails(lambda: getattr(myset, "onion"), "no .onion field or method")
verify.eq(getattr(myset, "onion", 42), 42)

# dir returns a new, sorted, mutable list
verify.eq(sorted(dir("")), dir("")) # sorted
dir("").append("!") # mutable
verify.true("!" not in dir("")) # new

# error messages should suggest spelling corrections
hf = struct(one = 1, two = 2, three = 3, forty_five = 45)
verify.fails(lambda: hf.One, 'no .One field.*did you mean .one')
verify.fails(lambda: hf.oone, 'no .oone field.*did you mean .one')
verify.fails(lambda: hf.FortyFive, 'no .FortyFive field.*did you mean .forty_five')
verify.fails(lambda: hf.trhee, 'no .trhee field.*did you mean .three')
verify.fails(lambda: hf.thirty, 'no .thirty field or method$') # no suggestion

# repr
verify.eq(repr(1), "1")
verify.eq(repr("x"), '"x"')
verify.eq(repr(["x", 1]), '["x", 1]')

# fail
---
fail() ### `fail: $`
x = 1//0 # unreachable
---
fail(1) ### `fail: 1`
---
fail(1, 2, 3) ### `fail: 1 2 3`
---
fail(1, 2, 3, sep="/") ### `fail: 1/2/3`
