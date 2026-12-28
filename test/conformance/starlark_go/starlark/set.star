# Tests of Starlark 'set'
# option:set option:globalreassign

# Sets are not a standard part of Starlark, so the features
# tested in this file must be enabled in the application by setting
# resolve.AllowSet.  (All sets are created by calls to the 'set'
# built-in or derived from operations on existing sets.)
# The semantics are subject to change as the spec evolves.

# TODO(adonovan): support set mutation:
# - del set[k]
# - set += iterable, perhaps?
# Test iterator invalidation.

load("verify.star", "verify", "freeze")

# literals
# Parser does not currently support {1, 2, 3}.
# TODO(adonovan): add test to syntax/testdata/errors.star.

# set comprehensions
# Parser does not currently support {x for x in y}.
# See syntax/testdata/errors.star.

# set constructor
verify.eq(type(set()), "set")
verify.eq(list(set()), [])
verify.eq(type(set([1, 3, 2, 3])), "set")
verify.eq(list(set([1, 3, 2, 3])), [1, 3, 2])
verify.eq(type(set("hello".elems())), "set")
verify.eq(list(set("hello".elems())), ["h", "e", "l", "o"])
verify.eq(list(set(range(3))), [0, 1, 2])
verify.fails(lambda : set(1), "got int, want iterable")
verify.fails(lambda : set(1, 2, 3), "got 3 arguments")
verify.fails(lambda : set([1, 2, {}]), "unhashable type: dict")

# truth
verify.true(not set())
verify.true(set([False]))
verify.true(set([1, 2, 3]))

x = set([1, 2, 3])
y = set([3, 4, 5])

# set + any is not defined
verify.fails(lambda : x + y, "unknown.*: set \\+ set")

# set | set
verify.eq(list(set("a".elems()) | set("b".elems())), ["a", "b"])
verify.eq(list(set("ab".elems()) | set("bc".elems())), ["a", "b", "c"])
verify.fails(lambda : set() | [], "unknown binary op: set | list")
verify.eq(type(x | y), "set")
verify.eq(list(x | y), [1, 2, 3, 4, 5])
verify.eq(list(x | set([5, 1])), [1, 2, 3, 5])
verify.eq(list(x | set((6, 5, 4))), [1, 2, 3, 6, 5, 4])

# set.union (allows any iterable for right operand)
verify.eq(list(set("a".elems()).union("b".elems())), ["a", "b"])
verify.eq(list(set("ab".elems()).union("bc".elems())), ["a", "b", "c"])
verify.eq(set().union([]), set())
verify.eq(type(x.union(y)), "set")
verify.eq(list(x.union()), [1, 2, 3])
verify.eq(list(x.union(y)), [1, 2, 3, 4, 5])
verify.eq(list(x.union(y, [6, 7])), [1, 2, 3, 4, 5, 6, 7])
verify.eq(list(x.union([5, 1])), [1, 2, 3, 5])
verify.eq(list(x.union((6, 5, 4))), [1, 2, 3, 6, 5, 4])
verify.fails(lambda : x.union([1, 2, {}]), "unhashable type: dict")
verify.fails(lambda : x.union(1, 2, 3), "argument #1 is not iterable: int")

# set.update (allows any iterable for the right operand)
# The update function will mutate the set so the tests below are
# scoped using a function.

def test_update_return_value():
    verify.eq(set(x).update(y), None)

test_update_return_value()

def test_update_elems_singular():
    s = set("a".elems())
    s.update("b".elems())
    verify.eq(list(s), ["a", "b"])

test_update_elems_singular()

def test_update_elems_multiple():
    s = set("a".elems())
    s.update("bc".elems())
    verify.eq(list(s), ["a", "b", "c"])

test_update_elems_multiple()

def test_update_empty():
    s = set()
    s.update([])
    verify.eq(s, set())

test_update_empty()

def test_update_set():
    s = set(x)
    s.update(y)
    verify.eq(list(s), [1, 2, 3, 4, 5])

test_update_set()

def test_update_set_multiple_args():
    s = set(x)
    s.update([11, 12], [11, 13, 14])
    verify.eq(list(s), [1, 2, 3, 11, 12, 13, 14])

test_update_set_multiple_args()

def test_update_list_intersecting():
    s = set(x)
    s.update([5, 1])
    verify.eq(list(s), [1, 2, 3, 5])

test_update_list_intersecting()

def test_update_list_non_intersecting():
    s = set(x)
    s.update([6, 5, 4])
    verify.eq(list(s), [1, 2, 3, 6, 5, 4])

test_update_list_non_intersecting()

def test_update_non_hashable():
    s = set(x)
    verify.fails(lambda: x.update([1, 2, {}]), "unhashable type: dict")

test_update_non_hashable()

def test_update_non_iterable():
    s = set(x)
    verify.fails(lambda: x.update(9), "update: argument #1 is not iterable: int")

test_update_non_iterable()

def test_update_kwargs():
    s = set(x)
    verify.fails(lambda: x.update(gee = [3, 4]), "update: does not accept keyword arguments")

test_update_kwargs()

def test_update_no_arg():
    s = set(x)
    s.update()
    verify.eq(list(s), [1, 2, 3])

test_update_no_arg()

# intersection, set & set or set.intersection(iterable)
verify.eq(list(set("a".elems()) & set("b".elems())), [])
verify.eq(list(set("ab".elems()) & set("bc".elems())), ["b"])
verify.eq(list(set("a".elems()).intersection("b".elems())), [])
verify.eq(list(set("ab".elems()).intersection("bc".elems())), ["b"])

# symmetric difference, set ^ set or set.symmetric_difference(iterable)
verify.eq(set([1, 2, 3]) ^ set([4, 5, 3]), set([1, 2, 4, 5]))
verify.eq(set([1,2,3,4]).symmetric_difference([3,4,5,6]), set([1,2,5,6]))
verify.eq(set([1,2,3,4]).symmetric_difference(set([])), set([1,2,3,4]))

def test_set_augmented_assign():
    x = set([1, 2, 3])
    x &= set([2, 3])
    verify.eq(x, set([2, 3]))
    x |= set([1])
    verify.eq(x, set([1, 2, 3]))
    x ^= set([4, 5, 3])
    verify.eq(x, set([1, 2, 4, 5]))

test_set_augmented_assign()

# len
verify.eq(len(x), 3)
verify.eq(len(y), 3)
verify.eq(len(x | y), 5)

# str
verify.eq(str(set([1])), "set([1])")
verify.eq(str(set([2, 3])), "set([2, 3])")
verify.eq(str(set([3, 2])), "set([3, 2])")

# comparison
verify.eq(x, x)
verify.eq(y, y)
verify.true(x != y)
verify.eq(set([1, 2, 3]), set([3, 2, 1]))

# iteration
verify.true(type([elem for elem in x]), "list")
verify.true(list([elem for elem in x]), [1, 2, 3])

def iter():
    list = []
    for elem in x:
        list.append(elem)
    return list

verify.eq(iter(), [1, 2, 3])

# sets are not indexable
verify.fails(lambda : x[0], "unhandled.*operation")

# adding and removing
add_set = set([1,2,3])
add_set.add(4)
verify.true(4 in add_set)
add_set.add(1)
verify.eq(list(add_set), [1, 2, 3, 4]) # adding existing element is a no-op and doesn't change iteration order
verify.fails(lambda: add_set.add([5]), "unhashable type: list")
def add_during_iteration(s, v):
    for _ in s:
        s.add(v)
verify.fails(lambda: add_during_iteration(add_set, 4), "cannot insert into hash table during iteration")
freeze(add_set)
verify.fails(lambda: add_set.add(4), "cannot insert into frozen hash table") # even a no-op mutation on a frozen set is an error
verify.fails(lambda: add_set.add(5), "cannot insert into frozen hash table")

# remove
remove_set = set([1,2,3])
remove_set.remove(3)
verify.true(3 not in remove_set)
verify.fails(lambda: remove_set.remove(3), "remove: missing key")
freeze(remove_set)
verify.fails(lambda: remove_set.remove(3), "cannot delete from frozen hash table")

# discard
discard_set = set([1,2,3])
discard_set.discard(3)
verify.true(3 not in discard_set)
verify.eq(discard_set.discard(3), None)
verify.fails(lambda: discard_set.discard([5]), "unhashable type: list")
def discard_during_iteration(s, v):
    for _ in s:
        s.discard(v)
verify.fails(lambda: discard_during_iteration(discard_set, 2), "cannot delete from hash table during iteration")
freeze(discard_set)
verify.fails(lambda: discard_set.discard(3), "cannot delete from frozen hash table") # even a no-op mutation on a frozen set is an error
verify.fails(lambda: discard_set.discard(1), "cannot delete from frozen hash table")

# update
update_set = set([1, 2, 3])
update_set.update([4])
verify.true(4 in update_set)
freeze(update_set)
verify.fails(lambda: update_set.update([5]), "cannot insert into frozen hash table")

# pop
pop_set = set([1,2,3])
verify.eq(pop_set.pop(), 1)
verify.eq(pop_set.pop(), 2)
verify.eq(pop_set.pop(), 3)
verify.fails(lambda: pop_set.pop(), "pop: empty set")
pop_set.add(1)
pop_set.add(2)
freeze(pop_set)
verify.fails(lambda: pop_set.pop(), "cannot delete from frozen hash table")

# clear
clear_set = set([1,2,3])
clear_set.clear()
verify.eq(len(clear_set), 0)
freeze(clear_set) # no mutation of frozen set because its already empty
verify.eq(clear_set.clear(), None) 

other_clear_set = set([1,2,3])
freeze(other_clear_set)
verify.fails(lambda: other_clear_set.clear(), "cannot clear frozen hash table")

# difference: set - set or set.difference(iterable)
verify.eq(set([1,2,3,4]).difference([1,2,3,4]), set([]))
verify.eq(set([1,2,3,4]).difference([1,2]), set([3,4]))
verify.eq(set([1,2,3,4]).difference([]), set([1,2,3,4]))
verify.eq(set([1,2,3,4]).difference(set([1,2,3])), set([4]))

verify.eq(set([1,2,3,4]) - set([1,2,3,4]), set())
verify.eq(set([1,2,3,4]) - set([1,2]), set([3,4]))

# issuperset: set >= set or set.issuperset(iterable)
verify.true(set([1,2,3]).issuperset([1,2]))
verify.true(not set([1,2,3]).issuperset(set([1,2,4])))
verify.fails(lambda: set([1,2,3]) >= set([1,2,3]), "set >= set not implemented")
verify.fails(lambda: set([1,2,3]) >= set([1,2]), "set >= set not implemented")
verify.fails(lambda: set([1,2,3]) >= set([1,2,4]), "set >= set not implemented")

# proper superset: set > set
verify.fails(lambda: set([1, 2, 3]) > set([1, 2]), "set > set not implemented")
verify.fails(lambda: set([1,2, 3]) > set([1, 2, 3]), "set > set not implemented")

# issubset: set <= set or set.issubset(iterable)
verify.true(set([1,2]).issubset([1,2,3]))
verify.true(not set([1,2,3]).issubset(set([1,2,4])))
verify.fails(lambda: set([1,2,3]) <= set([1,2,3]), "set <= set not implemented")
verify.fails(lambda: set([1,2]) <= set([1,2,3]), "set <= set not implemented")
verify.fails(lambda: set([1,2,3]) <= set([1,2,4]), "set <= set not implemented")

# proper subset: set < set
verify.fails(lambda: set([1,2]) < set([1,2,3]), "set < set not implemented")
verify.fails(lambda: set([1,2,3]) < set([1,2,3]), "set < set not implemented")

# methods that take one iterable reject a missing argument
verify.fails(lambda: set([1]).difference(), "difference: got 0 arguments, want 1")
verify.fails(lambda: set([1]).intersection(), "intersection: got 0 arguments, want 1")
verify.fails(lambda: set([1]).issubset(), "issubset: got 0 arguments, want 1")
verify.fails(lambda: set([1]).issuperset(), "issuperset: got 0 arguments, want 1")
verify.fails(lambda: set([1]).symmetric_difference(), "symmetric_difference: got 0 arguments, want 1")
