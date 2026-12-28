# Tests of Starlark assignment.

# This is a "chunked" file: each "---" effectively starts a new file.

# tuple assignment
load("verify.star", "verify")

() = () # empty ok

a, b, c = 1, 2, 3
verify.eq(a, 1)
verify.eq(b, 2)
verify.eq(c, 3)

(d, e, f,) = (1, 2, 3) # trailing comma ok
---
(a, b, c) = 1 ### "got int in sequence assignment"
---
(a, b) = () ### "too few values to unpack"
---
(a, b) = (1,) ### "too few values to unpack"
---
(a, b, c) = (1, 2) ### "too few values to unpack"
---
(a, b) = (1, 2, 3) ### "too many values to unpack"
---
() = 1 ### "got int in sequence assignment"
---
() = (1,) ### "too many values to unpack"
---
() = (1, 2) ### "too many values to unpack"
---
# list assignment
load("verify.star", "verify")

[] = [] # empty ok

[a, b, c] = [1, 2, 3]
verify.eq(a, 1)
verify.eq(b, 2)
verify.eq(c, 3)

[d, e, f,] = [1, 2, 3] # trailing comma ok
---
[a, b, c] = 1 ### "got int in sequence assignment"
---
[a, b] = [] ### "too few values to unpack"
---
[a, b] = [1] ### "too few values to unpack"
---
[a, b, c] = [1, 2] ### "too few values to unpack"
---
[a, b] = [1, 2, 3] ### "too many values to unpack"
---
[] = 1 ### "got int in sequence assignment"
---
[] = [1] ### "too many values to unpack"
---
[] = [1, 2] ### "too many values to unpack"
---
# A failed unpack must not leave the list locked for iteration.
load("verify.star", "verify")

x = [1, 2, 3]
def f():
    a, b = x
verify.fails(f, "too many values to unpack")
x.append(4)
verify.eq(x, [1, 2, 3, 4])
---
# list-tuple assignment
load("verify.star", "verify")

# empty ok
[] = ()
() = []

[a, b, c] = (1, 2, 3)
verify.eq(a, 1)
verify.eq(b, 2)
verify.eq(c, 3)

[a2, b2, c2] = 1, 2, 3 # bare tuple ok

(d, e, f) = [1, 2, 3]
verify.eq(d, 1)
verify.eq(e, 2)
verify.eq(f, 3)

[g, h, (i, j)] = (1, 2, [3, 4])
verify.eq(g, 1)
verify.eq(h, 2)
verify.eq(i, 3)
verify.eq(j, 4)

(k, l, [m, n]) = [1, 2, (3, 4)]
verify.eq(k, 1)
verify.eq(l, 2)
verify.eq(m, 3)
verify.eq(n, 4)

---
# misc assignment
load("verify.star", "verify")

def assignment():
  a = [1, 2, 3]
  a[1] = 5
  verify.eq(a, [1, 5, 3])
  a[-2] = 2
  verify.eq(a, [1, 2, 3])
  verify.eq("%d %d" % (5, 7), "5 7")
  x={}
  x[1] = 2
  x[1] += 3
  verify.eq(x[1], 5)
  def f12(): x[(1, "abc", {})] = 1
  verify.fails(f12, "unhashable type: dict")

assignment()

---
# augmented assignment

load("verify.star", "verify")

def f():
  x = 1
  x += 1
  verify.eq(x, 2)
  x *= 3
  verify.eq(x, 6)
f()

---
# effects of evaluating LHS occur only once

load("verify.star", "verify")

count = [0] # count[0] is the number of calls to f

def f():
  count[0] += 1
  return count[0]

x = [1, 2, 3]
x[f()] += 1

verify.eq(x, [1, 3, 3]) # sole call to f returned 1
verify.eq(count[0], 1) # f was called only once

---
# Order of evaluation.

load("verify.star", "verify")

calls = []

def f(name, result):
  calls.append(name)
  return result

# The right side is evaluated before the left in an ordinary assignment.
calls.clear()
f("array", [0])[f("index", 0)] = f("rhs", 0)
verify.eq(calls, ["rhs", "array", "index"])

calls.clear()
f("lhs1", [0])[0], f("lhs2", [0])[0] = f("rhs1", 0), f("rhs2", 0)
verify.eq(calls, ["rhs1", "rhs2", "lhs1", "lhs2"])

# Left side is evaluated first (and only once) in an augmented assignment.
calls.clear()
f("array", [0])[f("index", 0)] += f("addend", 1)
verify.eq(calls, ["array", "index", "addend"])

---
# global referenced before assignment

def f():
   return g ### "global variable g referenced before assignment"

f()

g = 1

---
# Free variables are captured by reference, so this is ok.
load("verify.star", "verify")

def f():
   def g():
     return outer
   outer = 1
   return g()

verify.eq(f(), 1)

---
load("verify.star", "verify")

printok = [False]

# This program should resolve successfully but fail dynamically.
# However, the Java implementation currently reports the dynamic
# error at the x=1 statement (b/33975425).  I think we need to simplify
# the resolver algorithm to what we have implemented.
def use_before_def():
  print(x) # dynamic error: local var referenced before assignment
  printok[0] = True
  x = 1  # makes 'x' local

verify.fails(use_before_def, 'local variable x referenced before assignment')
verify.true(not printok[0]) # execution of print statement failed

---
x = [1]
x.extend([2]) # ok

def f():
   x += [4] ### "local variable x referenced before assignment"

f()

---

z += 3 ### "global variable z referenced before assignment"

---
load("verify.star", "verify")

# It's ok to define a global that shadows a built-in...
list = []
verify.eq(type(list), "list")

# ...but then all uses refer to the global,
# even if they occur before the binding use.
# See github.com/google/skylark/issues/116.
verify.fails(lambda: tuple, "global variable tuple referenced before assignment")
tuple = ()

---
# option:set
# Same as above, but set is dialect-specific;
# we shouldn't notice any difference.
load("verify.star", "verify")

set = [1, 2, 3]
verify.eq(type(set), "list")

# As in Python 2 and Python 3,
# all 'in x' expressions in a comprehension are evaluated
# in the comprehension's lexical block, except the first,
# which is resolved in the outer block.
x = [[1, 2]]
verify.eq([x for x in x for y in x],
          [[1, 2], [1, 2]])

---
# A comprehension establishes a single new lexical block,
# not one per 'for' clause.
x = [1, 2]
_ = [x for _ in [3] for x in x] ### "local variable x referenced before assignment"

---
load("verify.star", "verify")

# assign singleton sequence to 1-tuple
(x,) = (1,)
verify.eq(x, 1)
(y,) = [1]
verify.eq(y, 1)

# assign 1-tuple to variable
z = (1,)
verify.eq(type(z), "tuple")
verify.eq(len(z), 1)
verify.eq(z[0], 1)

# assign value to parenthesized variable
(a) = 1
verify.eq(a, 1)

---
# (alondra has no value whose fields a file can set)
---
# destucturing assignment in a for loop.
load("verify.star", "verify")

def f():
  res = []
  for (x, y), z in [(["a", "b"], 3), (["c", "d"], 4)]:
    res.append((x, y, z))
  return res
verify.eq(f(), [("a", "b", 3), ("c", "d", 4)])

def g():
  a = {}
  for i, a[i] in [("one", 1), ("two", 2)]:
    pass
  return a
verify.eq(g(), {"one": 1, "two": 2})

---
# parenthesized LHS in augmented assignment (success)
# option:globalreassign
load("verify.star", "verify")

a = 5
(a) += 3
verify.eq(a, 8)

---
# parenthesized LHS in augmented assignment (error)

(a) += 5 ### "global variable a referenced before assignment"

---
# option:globalreassign option:loadbindsglobally
load("verify.star", "verify")
verify = 1
load("verify.star", "verify")

---
# option:loadbindsglobally
_ = verify ### "global variable verify referenced before assignment"
load("verify.star", "verify")

---
def f(): verify.eq(1, 1) # forward ref OK
load("verify.star", "verify")
f()

---
# option:loadbindsglobally
def f(): verify.eq(1, 1) # forward ref OK
load("verify.star", "verify")
f()
