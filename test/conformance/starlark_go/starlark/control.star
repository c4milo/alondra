# Tests of Starlark control flow

load("verify.star", "verify")

def controlflow():
  # elif
  x = 0
  if True:
    x=1
  elif False:
    verify.fail("else of true")
  else:
    verify.fail("else of else of true")
  verify.true(x)

  x = 0
  if False:
    verify.fail("then of false")
  elif True:
    x = 1
  else:
    verify.fail("else of true")
  verify.true(x)

  x = 0
  if False:
    verify.fail("then of false")
  elif False:
    verify.fail("then of false")
  else:
    x = 1
  verify.true(x)
controlflow()

def loops():
  y = ""
  for x in [1, 2, 3, 4, 5]:
    if x == 2:
      continue
    if x == 4:
      break
    y = y + str(x)
  return y
verify.eq(loops(), "13")

# return
g = 123
def f(x):
  for g in (1, 2, 3):
    if g == x:
      return g
verify.eq(f(2), 2)
verify.eq(f(4), None) # falling off end => return None
verify.eq(g, 123) # unchanged by local use of g in function
