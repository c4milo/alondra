# Tests of Starlark 'dict'

load("verify.star", "verify", "freeze")

# literals
verify.eq({}, {})
verify.eq({"a": 1}, {"a": 1})
verify.eq({"a": 1,}, {"a": 1})

# truth
verify.true({False: False})
verify.true(not {})

# dict + dict is no longer supported.
verify.fails(lambda: {"a": 1} + {"b": 2}, 'unknown binary op: dict \\+ dict')

# dict comprehension
verify.eq({x: x*x for x in range(3)}, {0: 0, 1: 1, 2: 4})

# dict.pop
x6 = {"a": 1, "b": 2}
verify.eq(x6.pop("a"), 1)
verify.eq(str(x6), '{"b": 2}')
verify.fails(lambda: x6.pop("c"), "pop: missing key")
verify.eq(x6.pop("c", 3), 3)
verify.eq(x6.pop("c", None), None) # default=None tests an edge case of UnpackArgs
verify.eq(x6.pop("b"), 2)
verify.eq(len(x6), 0)

# dict.popitem
x7 = {"a": 1, "b": 2}
verify.eq([x7.popitem(), x7.popitem()], [("a", 1), ("b", 2)])
verify.fails(x7.popitem, "empty dict")
verify.eq(len(x7), 0)

# dict.keys, dict.values
x8 = {"a": 1, "b": 2}
verify.eq(x8.keys(), ["a", "b"])
verify.eq(x8.values(), [1, 2])

# equality
verify.eq({"a": 1, "b": 2}, {"a": 1, "b": 2})
verify.eq({"a": 1, "b": 2,}, {"a": 1, "b": 2})
verify.eq({"a": 1, "b": 2}, {"b": 2, "a": 1})

# insertion order is preserved
verify.eq(dict([("a", 0), ("b", 1), ("c", 2), ("b", 3)]).keys(), ["a", "b", "c"])
verify.eq(dict([("b", 0), ("a", 1), ("b", 2), ("c", 3)]).keys(), ["b", "a", "c"])
verify.eq(dict([("b", 0), ("a", 1), ("b", 2), ("c", 3)])["b"], 2)
# ...even after rehashing (which currently occurs after key 'i'):
small = dict([("a", 0), ("b", 1), ("c", 2)])
small.update([("d", 4), ("e", 5), ("f", 6), ("g", 7), ("h", 8), ("i", 9), ("j", 10), ("k", 11)])
verify.eq(small.keys(), ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k"])

# Duplicate keys are not permitted in dictionary expressions (see b/35698444).
# (Nor in keyword args to function calls---checked by resolver.)
verify.fails(lambda: {"aa": 1, "bb": 2, "cc": 3, "bb": 4}, 'duplicate key: "bb"')

# Check that even with many positional args, keyword collisions are detected.
verify.fails(lambda: dict({'b': 3}, a=4, **dict(a=5)), 'multiple values for parameter "a"')
verify.fails(lambda: dict({'a': 2, 'b': 3}, a=4, **dict(a=5)), 'multiple values for parameter "a"')
# positional/keyword arg key collisions are ok
verify.eq(dict((['a', 2], ), a=4), {'a': 4})
verify.eq(dict((['a', 2], ['a', 3]), a=4), {'a': 4})

# index
def setIndex(d, k, v):
  d[k] = v

x9 = {}
verify.fails(lambda: x9["a"], 'key "a" not in dict')
x9["a"] = 1
verify.eq(x9["a"], 1)
verify.eq(x9, {"a": 1})
verify.fails(lambda: setIndex(x9, [], 2), 'unhashable type: list')
freeze(x9)
verify.fails(lambda: setIndex(x9, "a", 3), 'cannot insert into frozen hash table')

x9a = {}
x9a[1, 2] = 3  # unparenthesized tuple is allowed here
verify.eq(x9a.keys()[0], (1, 2))

# dict.get
x10 = {"a": 1}
verify.eq(x10.get("a"), 1)
verify.eq(x10.get("b"), None)
verify.eq(x10.get("a", 2), 1)
verify.eq(x10.get("b", 2), 2)

# dict.clear
x11 = {"a": 1}
verify.contains(x11, "a")
verify.eq(x11["a"], 1)
x11.clear()
verify.fails(lambda: x11["a"], 'key "a" not in dict')
verify.true("a" not in x11)
freeze(x11)
verify.fails(x11.clear, "cannot clear frozen hash table")

# dict.setdefault
x12 = {"a": 1}
verify.eq(x12.setdefault("a"), 1)
verify.eq(x12["a"], 1)
verify.eq(x12.setdefault("b"), None)
verify.eq(x12["b"], None)
verify.eq(x12.setdefault("c", 2), 2)
verify.eq(x12["c"], 2)
verify.eq(x12.setdefault("c", 3), 2)
verify.eq(x12["c"], 2)
freeze(x12)
verify.eq(x12.setdefault("a", 1), 1) # no change, no error
verify.fails(lambda: x12.setdefault("d", 1), "cannot insert into frozen hash table")

# dict.update
x13 = {"a": 1}
x13.update(a=2, b=3)
verify.eq(x13, {"a": 2, "b": 3})
x13.update([("b", 4), ("c", 5)])
verify.eq(x13, {"a": 2, "b": 4, "c": 5})
x13.update({"c": 6, "d": 7})
verify.eq(x13, {"a": 2, "b": 4, "c": 6, "d": 7})
freeze(x13)
verify.fails(lambda: x13.update({"a": 8}), "cannot insert into frozen hash table")

# dict as a sequence
#
# for loop
x14 = {1:2, 3:4}
def keys(dict):
  keys = []
  for k in dict: keys.append(k)
  return keys
verify.eq(keys(x14), [1, 3])
#
# comprehension
verify.eq([x for x in x14], [1, 3])
#
# varargs
def varargs(*args): return args
x15 = {"one": 1}
verify.eq(varargs(*x15), ("one",))

# kwargs parameter does not alias the **kwargs dict
def kwargs(**kwargs): return kwargs
x16 = kwargs(**x15)
verify.eq(x16, x15)
x15["two"] = 2 # mutate
verify.ne(x16, x15)

# iterator invalidation
def iterator1():
  dict = {1:1, 2:1}
  for k in dict:
    dict[2*k] = dict[k]
verify.fails(iterator1, "insert.*during iteration")

def iterator2():
  dict = {1:1, 2:1}
  for k in dict:
    dict.pop(k)
verify.fails(iterator2, "delete.*during iteration")

def iterator3():
  def f(d):
    d[3] = 3
  dict = {1:1, 2:1}
  _ = [f(dict) for x in dict]
verify.fails(iterator3, "insert.*during iteration")

# This assignment is not a modification-during-iteration:
# the sequence x should be completely iterated before
# the assignment occurs.
def f():
  x = {1:2, 2:4}
  a, x[0] = x
  verify.eq(a, 1)
  verify.eq(x, {1: 2, 2: 4, 0: 2})
f()

# Regression test for a bug in hashtable.delete
def test_delete():
  d = {}

  # delete tail first
  d["one"] = 1
  d["two"] = 2
  verify.eq(str(d), '{"one": 1, "two": 2}')
  d.pop("two")
  verify.eq(str(d), '{"one": 1}')
  d.pop("one")
  verify.eq(str(d), '{}')

  # delete head first
  d["one"] = 1
  d["two"] = 2
  verify.eq(str(d), '{"one": 1, "two": 2}')
  d.pop("one")
  verify.eq(str(d), '{"two": 2}')
  d.pop("two")
  verify.eq(str(d), '{}')

  # delete middle
  d["one"] = 1
  d["two"] = 2
  d["three"] = 3
  verify.eq(str(d), '{"one": 1, "two": 2, "three": 3}')
  d.pop("two")
  verify.eq(str(d), '{"one": 1, "three": 3}')
  d.pop("three")
  verify.eq(str(d), '{"one": 1}')
  d.pop("one")
  verify.eq(str(d), '{}')

test_delete()

# Regression test for github.com/google/starlark-go/issues/128.
verify.fails(lambda: dict(None), 'got NoneType, want iterable')
verify.fails(lambda: {}.update(None), 'got NoneType, want iterable')

---
# Verify position of an "unhashable key" error in a dict literal.

_ = {
    "one": 1,
    ["two"]: 2, ### "unhashable type: list"
    "three": 3,
}

---
# Verify position of a "duplicate key" error in a dict literal.

_ = {
    "one": 1,
    "one": 1, ### `duplicate key: "one"`
    "three": 3,
}

---
# Verify position of an "unhashable key" error in a dict comprehension.

_ = {
    k: v ### "unhashable type: list"
    for k, v in [
        ("one", 1),
        (["two"], 2),
        ("three", 3),
    ]
}


---
# dict | dict (union)

load("verify.star", "verify", "freeze")

empty_dict = dict()
dict_with_a_b = dict(a=1, b=[1, 2])
dict_with_b = dict(b=[1, 2])
dict_with_other_b = dict(b=[3, 4])

verify.eq(empty_dict | dict_with_a_b, dict_with_a_b)
# Verify iteration order.
verify.eq((empty_dict | dict_with_a_b).items(), dict_with_a_b.items())
verify.eq(dict_with_a_b | empty_dict, dict_with_a_b)
verify.eq((dict_with_a_b | empty_dict).items(), dict_with_a_b.items())
verify.eq(dict_with_b | dict_with_a_b, dict_with_a_b)
verify.eq((dict_with_b | dict_with_a_b).items(), dict(b=[1, 2], a=1).items())
verify.eq(dict_with_a_b | dict_with_b, dict_with_a_b)
verify.eq((dict_with_a_b | dict_with_b).items(), dict_with_a_b.items())
verify.eq(dict_with_b | dict_with_other_b, dict_with_other_b)
verify.eq((dict_with_b | dict_with_other_b).items(), dict_with_other_b.items())
verify.eq(dict_with_other_b | dict_with_b, dict_with_b)
verify.eq((dict_with_other_b | dict_with_b).items(), dict_with_b.items())

verify.eq(empty_dict, dict())
verify.eq(dict_with_b, dict(b=[1,2]))

verify.fails(lambda: dict() | [], "unknown binary op: dict [|] list")

# dict |= dict (in-place union)

def test_dict_union_assignment():
    x = dict()
    saved = x
    x |= {"a": 1}
    x |= {"b": 2}
    x |= {"c": "3", 7: 4}
    x |= {"b": "5", "e": 6}
    want = {"a": 1, "b": "5", "c": "3", 7: 4, "e": 6}
    verify.eq(x, want)
    verify.eq(x.items(), want.items())
    verify.eq(saved, x) # they are aliases

    a = {8: 1, "b": 2}
    b = {"b": 1, "c": 6}
    c = {"d": 7}
    d = {(5, "a"): ("c", 8)}
    orig_a, orig_c = a, c
    a |= b
    c |= a
    c |= d
    expected_2 = {"d": 7, 8: 1, "b": 1, "c": 6, (5, "a"): ("c", 8)}
    verify.eq(c, expected_2)
    verify.eq(c.items(), expected_2.items())
    verify.eq(b, {"b": 1, "c": 6})

    # aliasing:
    verify.eq(a, orig_a)
    verify.eq(c, orig_c)
    a.clear()
    c.clear()
    verify.eq(a, orig_a)
    verify.eq(c, orig_c)

test_dict_union_assignment()

def dict_union_assignment_type_mismatch():
    some_dict = dict()
    some_dict |= []

verify.fails(dict_union_assignment_type_mismatch, "unknown binary op: dict [|] list")