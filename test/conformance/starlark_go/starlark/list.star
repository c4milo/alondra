# Tests of Starlark 'list'

load("verify.star", "verify", "freeze")

# literals
verify.eq([], [])
verify.eq([1], [1])
verify.eq([1], [1])
verify.eq([1, 2], [1, 2])
verify.ne([1, 2, 3], [1, 2, 4])

# truth
verify.true([0])
verify.true(not [])

# indexing, x[i]
abc = list("abc".elems())
verify.fails(lambda: abc[-4], "list index -4 out of range \\[-3:2]")
verify.eq(abc[-3], "a")
verify.eq(abc[-2], "b")
verify.eq(abc[-1], "c")
verify.eq(abc[0], "a")
verify.eq(abc[1], "b")
verify.eq(abc[2], "c")
verify.fails(lambda: abc[3], "list index 3 out of range \\[-3:2]")

# x[i] = ...
x3 = [0, 1, 2]
x3[1] = 2
x3[2] += 3
verify.eq(x3, [0, 2, 5])

def f2():
    x3[3] = 4

verify.fails(f2, "out of range")
freeze(x3)

def f3():
    x3[0] = 0

verify.fails(f3, "cannot assign to element of frozen list")
verify.fails(x3.clear, "cannot clear frozen list")

# list + list
verify.eq([1, 2, 3] + [3, 4, 5], [1, 2, 3, 3, 4, 5])
verify.fails(lambda: [1, 2] + (3, 4), "unknown.*list \\+ tuple")
verify.fails(lambda: (1, 2) + [3, 4], "unknown.*tuple \\+ list")

# list * int,  int * list
verify.eq(abc * 0, [])
verify.eq(abc * -1, [])
verify.eq(abc * 1, abc)
verify.eq(abc * 3, ["a", "b", "c", "a", "b", "c", "a", "b", "c"])
verify.eq(0 * abc, [])
verify.eq(-1 * abc, [])
verify.eq(1 * abc, abc)
verify.eq(3 * abc, ["a", "b", "c", "a", "b", "c", "a", "b", "c"])

# list comprehensions
verify.eq([2 * x for x in [1, 2, 3]], [2, 4, 6])
verify.eq([2 * x for x in [1, 2, 3] if x > 1], [4, 6])
verify.eq(
    [(x, y) for x in [1, 2] for y in [3, 4]],
    [(1, 3), (1, 4), (2, 3), (2, 4)],
)
verify.eq([(x, y) for x in [1, 2] if x == 2 for y in [3, 4]], [(2, 3), (2, 4)])
verify.eq([2 * x for x in (1, 2, 3)], [2, 4, 6])
verify.eq([x for x in "abc".elems()], ["a", "b", "c"])
verify.eq([x for x in {"a": 1, "b": 2}], ["a", "b"])
verify.eq([(y, x) for x, y in {1: 2, 3: 4}.items()], [(2, 1), (4, 3)])

# corner cases of parsing:
verify.eq([x for x in range(12) if x % 2 == 0 if x % 3 == 0], [0, 6])
verify.eq([x for x in [1, 2] if lambda: None], [1, 2])
verify.eq([x for x in [1, 2] if (lambda: 3 if True else 4)], [1, 2])

# list function
verify.eq(list(), [])
verify.eq(list("ab".elems()), ["a", "b"])

# A list comprehension defines a separate lexical block,
# whether at top-level...
a = [1, 2]
b = [a for a in [3, 4]]
verify.eq(a, [1, 2])
verify.eq(b, [3, 4])

# ...or local to a function.
def listcompblock():
    c = [1, 2]
    d = [c for c in [3, 4]]
    verify.eq(c, [1, 2])
    verify.eq(d, [3, 4])

listcompblock()

# list.pop
x4 = [1, 2, 3, 4, 5]
verify.fails(lambda: x4.pop(-6), "index -6 out of range \\[-5:4]")
verify.fails(lambda: x4.pop(6), "index 6 out of range \\[-5:4]")
verify.eq(x4.pop(), 5)
verify.eq(x4, [1, 2, 3, 4])
verify.eq(x4.pop(1), 2)
verify.eq(x4, [1, 3, 4])
verify.eq(x4.pop(0), 1)
verify.eq(x4, [3, 4])
verify.eq(x4.pop(-2), 3)
verify.eq(x4, [4])
verify.eq(x4.pop(-1), 4)
verify.eq(x4, [])

# TODO(adonovan): test uses of list as sequence
# (for loop, comprehension, library functions).

# x += y for lists is equivalent to x.extend(y).
# y may be a sequence.
# TODO: Test that side-effects of 'x' occur only once.
def list_extend():
    a = [1, 2, 3]
    b = a
    a = a + [4]  # creates a new list
    verify.eq(a, [1, 2, 3, 4])
    verify.eq(b, [1, 2, 3])  # b is unchanged

    a = [1, 2, 3]
    b = a
    a += [4]  # updates a (and thus b) in place
    verify.eq(a, [1, 2, 3, 4])
    verify.eq(b, [1, 2, 3, 4])  # alias observes the change

    a = [1, 2, 3]
    b = a
    a.extend([4])  # updates existing list
    verify.eq(a, [1, 2, 3, 4])
    verify.eq(b, [1, 2, 3, 4])  # alias observes the change

list_extend()

# Unlike list.extend(iterable), list += iterable makes its LHS name local.
a_list = []

def f4():
    a_list += [1]  # binding use => a_list is a local var

verify.fails(f4, "local variable a_list referenced before assignment")

# list += <not iterable>
def f5():
    x = []
    x += 1

verify.fails(f5, "unknown binary op: list \\+ int")

# frozen list += iterable
def f6():
    x = []
    freeze(x)
    x += [1]

verify.fails(f6, "cannot apply \\+= to frozen list")

# append
x5 = [1, 2, 3]
x5.append(4)
x5.append("abc")
verify.eq(x5, [1, 2, 3, 4, "abc"])

# extend
x5a = [1, 2, 3]
x5a.extend("abc".elems())  # string
x5a.extend((True, False))  # tuple
verify.eq(x5a, [1, 2, 3, "a", "b", "c", True, False])

# list.insert
def insert_at(index):
    x = list(range(3))
    x.insert(index, 42)
    return x

verify.eq(insert_at(-99), [42, 0, 1, 2])
verify.eq(insert_at(-2), [0, 42, 1, 2])
verify.eq(insert_at(-1), [0, 1, 42, 2])
verify.eq(insert_at(0), [42, 0, 1, 2])
verify.eq(insert_at(1), [0, 42, 1, 2])
verify.eq(insert_at(2), [0, 1, 42, 2])
verify.eq(insert_at(3), [0, 1, 2, 42])
verify.eq(insert_at(4), [0, 1, 2, 42])

# list.remove
def remove(v):
    x = [3, 1, 4, 1]
    x.remove(v)
    return x

verify.eq(remove(3), [1, 4, 1])
verify.eq(remove(1), [3, 4, 1])
verify.eq(remove(4), [3, 1, 1])
verify.fails(lambda: [3, 1, 4, 1].remove(42), "remove: element not found")

# list.index
bananas = list("bananas".elems())
verify.eq(bananas.index("a"), 1)  # bAnanas
verify.fails(lambda: bananas.index("d"), "value not in list")

# start
verify.eq(bananas.index("a", -1000), 1)  # bAnanas
verify.eq(bananas.index("a", 0), 1)  # bAnanas
verify.eq(bananas.index("a", 1), 1)  # bAnanas
verify.eq(bananas.index("a", 2), 3)  # banAnas
verify.eq(bananas.index("a", 3), 3)  # banAnas
verify.eq(bananas.index("b", 0), 0)  # Bananas
verify.eq(bananas.index("n", -3), 4)  # banaNas
verify.fails(lambda: bananas.index("n", -2), "value not in list")
verify.eq(bananas.index("s", -2), 6)  # bananaS
verify.fails(lambda: bananas.index("b", 1), "value not in list")

# start, end
verify.eq(bananas.index("s", -1000, 7), 6)  # bananaS
verify.fails(lambda: bananas.index("s", -1000, 6), "value not in list")
verify.fails(lambda: bananas.index("d", -1000, 1000), "value not in list")

# slicing, x[i:j:k]
verify.eq(bananas[6::-2], list("snnb".elems()))
verify.eq(bananas[5::-2], list("aaa".elems()))
verify.eq(bananas[4::-2], list("nnb".elems()))
verify.eq(bananas[99::-2], list("snnb".elems()))
verify.eq(bananas[100::-2], list("snnb".elems()))
# TODO(adonovan): many more tests

# iterator invalidation
def iterator1():
    list = [0, 1, 2]
    for x in list:
        list[x] = 2 * x
    return list

verify.fails(iterator1, "assign to element.* during iteration")

def iterator2():
    list = [0, 1, 2]
    for x in list:
        list.remove(x)

verify.fails(iterator2, "remove.*during iteration")

def iterator3():
    list = [0, 1, 2]
    for x in list:
        list.append(3)

verify.fails(iterator3, "append.*during iteration")

def iterator4():
    list = [0, 1, 2]
    for x in list:
        list.extend([3, 4])

verify.fails(iterator4, "extend.*during iteration")

def iterator5():
    def f(x):
        x.append(4)

    list = [1, 2, 3]
    _ = [f(list) for x in list]

verify.fails(iterator5, "append.*during iteration")
