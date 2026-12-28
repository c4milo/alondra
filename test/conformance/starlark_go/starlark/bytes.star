# Tests of 'bytes' (immutable byte strings).

load("verify.star", "verify")

# bytes(string) -- UTF-k to UTF-8 transcoding with U+FFFD replacement
hello = bytes("hello, 世界")
goodbye = bytes("goodbye")
empty = bytes("")
nonprinting = bytes("\t\n\x7F\u200D")  # TAB, NEWLINE, DEL, ZERO_WIDTH_JOINER
verify.eq(bytes("hello, 世界"[:-1]), b"hello, 世��")

# bytes(iterable of int) -- construct from numeric byte values
verify.eq(bytes([65, 66, 67]), b"ABC")
verify.eq(bytes((65, 66, 67)), b"ABC")
verify.eq(bytes([0xf0, 0x9f, 0x98, 0xbf]), b"😿")
verify.fails(lambda: bytes([300]),
             "at index 0, 300 out of range .want value in unsigned 8-bit range")
verify.fails(lambda: bytes([b"a"]),
             "at index 0, got bytes, want int")
verify.fails(lambda: bytes(1), "want string, bytes, or iterable of ints")

# literals
verify.eq(b"hello, 世界", hello)
verify.eq(b"goodbye", goodbye)
verify.eq(b"", empty)
verify.eq(b"\t\n\x7F\u200D", nonprinting)
verify.ne("abc", b"abc")
verify.eq(b"\012\xff\u0400\U0001F63F", b"\n\xffЀ😿") # see scanner tests for more
verify.eq(rb"\r\n\t", b"\\r\\n\\t") # raw

# type
verify.eq(type(hello), "bytes")

# len
verify.eq(len(hello), 13)
verify.eq(len(goodbye), 7)
verify.eq(len(empty), 0)
verify.eq(len(b"A"), 1)
verify.eq(len(b"Ѐ"), 2)
verify.eq(len(b"世"), 3)
verify.eq(len(b"😿"), 4)

# truth
verify.true(hello)
verify.true(goodbye)
verify.true(not empty)

# str(bytes) does UTF-8 to UTF-k transcoding.
# TODO(adonovan): specify.
verify.eq(str(hello), "hello, 世界")
verify.eq(str(hello[:-1]), "hello, 世��")  # incomplete UTF-8 encoding => U+FFFD
verify.eq(str(goodbye), "goodbye")
verify.eq(str(empty), "")
verify.eq(str(nonprinting), "\t\n\x7f\u200d")
verify.eq(str(b"\xED\xB0\x80"), "���") # UTF-8 encoding of unpaired surrogate => U+FFFD x 3

# repr
verify.eq(repr(hello), r'b"hello, 世界"')
verify.eq(repr(hello[:-1]), r'b"hello, 世\xe7\x95"')  # (incomplete UTF-8 encoding )
verify.eq(repr(goodbye), 'b"goodbye"')
verify.eq(repr(empty), 'b""')
verify.eq(repr(nonprinting), 'b"\\t\\n\\x7f\\u200d"')

# equality
verify.eq(hello, hello)
verify.ne(hello, goodbye)
verify.eq(b"goodbye", goodbye)

# ordered comparison
verify.lt(b"abc", b"abd")
verify.lt(b"abc", b"abcd")
verify.lt(b"\x7f", b"\x80") # bytes compare as uint8, not int8

# bytes are dict-hashable
dict = {hello: 1, goodbye: 2}
dict[b"goodbye"] = 3
verify.eq(len(dict), 2)
verify.eq(dict[goodbye], 3)

# hash(bytes) is 32-bit FNV-1a.
verify.eq(hash(b""), 0x811c9dc5)
verify.eq(hash(b"a"), 0xe40c292c)
verify.eq(hash(b"ab"), 0x4d2505ca)
verify.eq(hash(b"abc"), 0x1a47e90b)

# indexing
verify.eq(goodbye[0], 103)
verify.eq(goodbye[-1], 101)
verify.fails(lambda: goodbye[100], "out of range")

# slicing
verify.eq(goodbye[:4], b"good")
verify.eq(goodbye[4:], b"bye")
verify.eq(goodbye[::2], b"gobe")
verify.eq(goodbye[3:4], b"d")  # special case: len=1
verify.eq(goodbye[4:4], b"")  # special case: len=0

# bytes in bytes
verify.eq(b"bc" in b"abcd", True)
verify.eq(b"bc" in b"dcab", False)
verify.fails(lambda: "bc" in b"dcab", "requires bytes or int as left operand, not string")

# int in bytes
verify.eq(97 in b"abc", True)  # 97='a'
verify.eq(100 in b"abc", False) # 100='d'
verify.fails(lambda: 256 in b"abc", "int in bytes: 256 out of range")
verify.fails(lambda: -1 in b"abc", "int in bytes: -1 out of range")

# ord   TODO(adonovan): specify
verify.eq(ord(b"a"), 97)
verify.fails(lambda: ord(b"ab"), "ord: bytes has length 2, want 1")
verify.fails(lambda: ord(b""), "ord: bytes has length 0, want 1")

# concatenation (bytes + bytes)
# The compiler folds sums of adjacent bytes literals, so each case below keeps at
# least one operand dynamic to exercise the interpreter instead.
def concat(x, y):
    return x + y

verify.eq(concat(b"abc", b"def"), b"abc" + b"def")  # both paths must agree
verify.eq(goodbye + b"!", b"goodbye!")
verify.eq(b"good" + goodbye[4:], goodbye)
verify.eq(b"[" + goodbye + b"]", b"[goodbye]")
verify.eq(goodbye + empty, goodbye)
verify.eq(empty + goodbye, goodbye)

# Concatenation joins bytes, not text: no UTF-8 validation or U+FFFD replacement.
verify.eq(concat(b"\xed\xb0", b"\x80"), b"\xed\xb0\x80")
verify.eq(concat(hello[:-1], hello[-1:]), hello)  # split mid-code-point

def inplace():
    x = goodbye
    x += b"!"
    return x

verify.eq(inplace(), b"goodbye!")

# Text and binary strings do not mix.
verify.fails(lambda: goodbye + "!", "unknown binary op: bytes \\+ string")
verify.fails(lambda: "!" + goodbye, "unknown binary op: string \\+ bytes")

# repeat (bytes * int)
verify.eq(goodbye * 3, b"goodbyegoodbyegoodbye")
verify.eq(3 * goodbye, b"goodbyegoodbyegoodbye")

# elems() returns an iterable value over 1-byte substrings.
verify.eq(type(hello.elems()), "bytes.elems")
verify.eq(str(hello.elems()), "b\"hello, 世界\".elems()")
verify.eq(list(hello.elems()), [104, 101, 108, 108, 111, 44, 32, 228, 184, 150, 231, 149, 140])
verify.eq(bytes([104, 101, 108, 108, 111, 44, 32, 228, 184, 150, 231, 149, 140]), hello)
verify.eq(list(goodbye.elems()), [103, 111, 111, 100, 98, 121, 101])
verify.eq(list(empty.elems()), [])
verify.eq(bytes(hello.elems()), hello) # bytes(iterable) is dual to bytes.elems()

# x[i] = ...
def f():
    b"abc"[1] = b"B"

verify.fails(f, "bytes.*does not support.*assignment")

# TODO(adonovan): the specification is not finalized in many areas:
# - chr, ord functions
# - encoding/decoding bytes to string.
# - methods: find, index, split, etc.
#
# Summary of string operations (put this in spec).
#
# string to number:
# - bytes[i]  returns numeric value of ith byte.
# - ord(string)  returns numeric value of sole code point in string.
# - ord(string[i])  is not a useful operation: fails on non-ASCII; see below.
#   Q. Perhaps ord should return the first (not sole) code point? Then it becomes a UTF-8 decoder.
#      Perhaps ord(string, index=int) should apply the index and relax the len=1 check.
# - string.codepoint()  iterates over 1-codepoint substrings.
# - string.codepoint_ords()  iterates over numeric values of code points in string.
# - string.elems()  iterates over 1-element (UTF-k code) substrings.
# - string.elem_ords()  iterates over numeric UTF-k code values.
# - string.elem_ords()[i]  returns numeric value of ith element (UTF-k code).
# - string.elems()[i]  returns substring of a single element (UTF-k code).
# - int(string)  parses string as decimal (or other) numeric literal.
#
# number to string:
# - chr(int) returns string, UTF-k encoding of Unicode code point (like Python).
#   Redundant with '%c' % int (which Python2 calls 'unichr'.)
# - bytes(chr(int)) returns byte string containing UTF-8 encoding of one code point.
# - bytes([int]) returns 1-byte string (with regrettable list allocation).
# - str(int) - format number as decimal.
