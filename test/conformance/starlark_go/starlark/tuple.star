# Tests of Starlark 'tuple'

load("verify.star", "verify")

# literal
verify.eq((), ())
verify.eq((1), 1)
verify.eq((1,), (1,))
verify.ne((1), (1,))
verify.eq((1, 2), (1, 2))
verify.eq((1, 2, 3, 4, 5), (1, 2, 3, 4, 5))
verify.ne((1, 2, 3), (1, 2, 4))

# truth
verify.true((False,))
verify.true((False, False))
verify.true(not ())

# indexing, x[i]
verify.eq(("a", "b")[0], "a")
verify.eq(("a", "b")[1], "b")

# slicing, x[i:j]
verify.eq("abcd"[0:4:1], "abcd")
verify.eq("abcd"[::2], "ac")
verify.eq("abcd"[1::2], "bd")
verify.eq("abcd"[4:0:-1], "dcb")
banana = tuple("banana".elems())
verify.eq(banana[7::-2], tuple("aaa".elems()))
verify.eq(banana[6::-2], tuple("aaa".elems()))
verify.eq(banana[5::-2], tuple("aaa".elems()))
verify.eq(banana[4::-2], tuple("nnb".elems()))

# tuple
verify.eq(tuple(), ())
verify.eq(tuple("abc".elems()), ("a", "b", "c"))
verify.eq(tuple(["a", "b", "c"]), ("a", "b", "c"))
verify.eq(tuple([1]), (1,))
verify.fails(lambda: tuple(1), "got int, want iterable")

# tuple * int,  int * tuple
abc = tuple("abc".elems())
verify.eq(abc * 0, ())
verify.eq(abc * -1, ())
verify.eq(abc * 1, abc)
verify.eq(abc * 3, ("a", "b", "c", "a", "b", "c", "a", "b", "c"))
verify.eq(0 * abc, ())
verify.eq(-1 * abc, ())
verify.eq(1 * abc, abc)
verify.eq(3 * abc, ("a", "b", "c", "a", "b", "c", "a", "b", "c"))
verify.fails(lambda: abc * (1000000 * 1000000), "repeat count 1000000000000 too large")
verify.fails(lambda: abc * 1000000 * 1000000, "excessive repeat \\(3000000 \\* 1000000 elements")

# TODO(adonovan): test use of tuple as sequence
# (for loop, comprehension, library functions).
