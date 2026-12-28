# Tests of Starlark 'string'
# option:set

load("verify.star", "verify")

# raw string literals:
verify.eq(r"a\bc", "a\\bc")

# truth
verify.true("abc")
verify.true(chr(0))
verify.true(not "")

# str + str
verify.eq("a" + "b" + "c", "abc")

# str * int,  int * str
verify.eq("abc" * 0, "")
verify.eq("abc" * -1, "")
verify.eq("abc" * 1, "abc")
verify.eq("abc" * 5, "abcabcabcabcabc")
verify.eq(0 * "abc", "")
verify.eq(-1 * "abc", "")
verify.eq(1 * "abc", "abc")
verify.eq(5 * "abc", "abcabcabcabcabc")
verify.fails(lambda: 1.0 * "abc", "unknown.*float \\* str")
verify.fails(lambda: "abc" * (1000000 * 1000000), "repeat count 1000000000000 too large")
verify.fails(lambda: "abc" * 1000000 * 1000000, "excessive repeat \\(3000000 \\* 1000000 elements")

# len
verify.eq(len("Hello, 世界!"), 14)
verify.eq(len("𐐷"), 4)  # U+10437 has a 4-byte UTF-8 encoding (and a 2-code UTF-16 encoding)

# chr & ord
verify.eq(chr(65), "A")  # 1-byte UTF-8 encoding
verify.eq(chr(1049), "Й")  # 2-byte UTF-8 encoding
verify.eq(chr(0x1F63F), "😿")  # 4-byte UTF-8 encoding
verify.fails(lambda: chr(-1), "Unicode code point -1 out of range \\(<0\\)")
verify.fails(lambda: chr(0x110000), "Unicode code point U\\+110000 out of range \\(>0x10FFFF\\)")
verify.eq(ord("A"), 0x41)
verify.eq(ord("Й"), 0x419)
verify.eq(ord("世"), 0x4e16)
verify.eq(ord("😿"), 0x1F63F)
verify.eq(ord("Й"[1:]), 0xFFFD)  # = Unicode replacement character
verify.fails(lambda: ord("abc"), "string encodes 3 Unicode code points, want 1")
verify.fails(lambda: ord(""), "string encodes 0 Unicode code points, want 1")
verify.fails(lambda: ord("😿"[1:]), "string encodes 3 Unicode code points, want 1")  # 3 x 0xFFFD

# string.codepoint_ords
verify.eq(type("abcЙ😿".codepoint_ords()), "string.codepoints")
verify.eq(str("abcЙ😿".codepoint_ords()), '"abcЙ😿".codepoint_ords()')
verify.eq(list("abcЙ😿".codepoint_ords()), [97, 98, 99, 1049, 128575])
verify.eq(list(("A" + "😿Z"[1:]).codepoint_ords()), [ord("A"), 0xFFFD, 0xFFFD, 0xFFFD, ord("Z")])
verify.eq(list("".codepoint_ords()), [])
verify.fails(lambda: "abcЙ😿".codepoint_ords()[2], "unhandled index")  # not indexable
verify.eq(len("abcЙ😿".codepoint_ords()), 5)

# string.codepoints
verify.eq(type("abcЙ😿".codepoints()), "string.codepoints")
verify.eq(str("abcЙ😿".codepoints()), '"abcЙ😿".codepoints()')
verify.eq(list("abcЙ😿".codepoints()), ["a", "b", "c", "Й", "😿"])
verify.eq(list(("A" + "😿Z"[1:]).codepoints()), ["A", "�", "�", "�", "Z"])
verify.eq(list("".codepoints()), [])
verify.fails(lambda: "abcЙ😿".codepoints()[2], "unhandled index")  # not indexable
verify.eq(len("abcЙ😿".codepoints()), 5)

# string.elem_ords
verify.eq(type("abcЙ😿".elem_ords()), "string.elems")
verify.eq(str("abcЙ😿".elem_ords()), '"abcЙ😿".elem_ords()')
verify.eq(list("abcЙ😿".elem_ords()), [97, 98, 99, 208, 153, 240, 159, 152, 191])
verify.eq(list(("A" + "😿Z"[1:]).elem_ords()), [65, 159, 152, 191, 90])
verify.eq(list("".elem_ords()), [])
verify.eq("abcЙ😿".elem_ords()[2], 99)  # indexable
verify.eq(len("abcЙ😿".elem_ords()), 9)  # known length

# string.elems (1-byte substrings, which are invalid text)
verify.eq(type("abcЙ😿".elems()), "string.elems")
verify.eq(str("abcЙ😿".elems()), '"abcЙ😿".elems()')
verify.eq(
    repr(list("abcЙ😿".elems())),
    r'["a", "b", "c", "\xd0", "\x99", "\xf0", "\x9f", "\x98", "\xbf"]',
)
verify.eq(
    repr(list(("A" + "😿Z"[1:]).elems())),
    r'["A", "\x9f", "\x98", "\xbf", "Z"]',
)
verify.eq(list("".elems()), [])
verify.eq("abcЙ😿".elems()[2], "c")  # indexable
verify.eq(len("abcЙ😿".elems()), 9)  # known length

# indexing, x[i]
verify.eq("Hello, 世界!"[0], "H")
verify.eq(repr("Hello, 世界!"[7]), r'"\xe4"')  # (invalid text)
verify.eq("Hello, 世界!"[13], "!")
verify.fails(lambda: "abc"[-4], "out of range")
verify.eq("abc"[-3], "a")
verify.eq("abc"[-2], "b")
verify.eq("abc"[-1], "c")
verify.eq("abc"[0], "a")
verify.eq("abc"[1], "b")
verify.eq("abc"[2], "c")
verify.fails(lambda: "abc"[4], "out of range")

# x[i] = ...
def f():
    "abc"[1] = "B"

verify.fails(f, "string.*does not support.*assignment")

# slicing, x[i:j]
verify.eq("abc"[:], "abc")
verify.eq("abc"[-4:], "abc")
verify.eq("abc"[-3:], "abc")
verify.eq("abc"[-2:], "bc")
verify.eq("abc"[-1:], "c")
verify.eq("abc"[0:], "abc")
verify.eq("abc"[1:], "bc")
verify.eq("abc"[2:], "c")
verify.eq("abc"[3:], "")
verify.eq("abc"[4:], "")
verify.eq("abc"[:-4], "")
verify.eq("abc"[:-3], "")
verify.eq("abc"[:-2], "a")
verify.eq("abc"[:-1], "ab")
verify.eq("abc"[:0], "")
verify.eq("abc"[:1], "a")
verify.eq("abc"[:2], "ab")
verify.eq("abc"[:3], "abc")
verify.eq("abc"[:4], "abc")
verify.eq("abc"[1:2], "b")
verify.eq("abc"[2:1], "")
verify.eq(repr("😿"[:1]), r'"\xf0"')  # (invalid text)

# non-unit strides
verify.eq("abcd"[0:4:1], "abcd")
verify.eq("abcd"[::2], "ac")
verify.eq("abcd"[1::2], "bd")
verify.eq("abcd"[4:0:-1], "dcb")
verify.eq("banana"[7::-2], "aaa")
verify.eq("banana"[6::-2], "aaa")
verify.eq("banana"[5::-2], "aaa")
verify.eq("banana"[4::-2], "nnb")
verify.eq("banana"[::-1], "ananab")
verify.eq("banana"[None:None:-2], "aaa")
verify.fails(lambda: "banana"[1.0::], "invalid start index: got float, want int")
verify.fails(lambda: "banana"[:"":], "invalid end index: got string, want int")
verify.fails(lambda: "banana"[:"":True], "invalid slice step: got bool, want int")

# in, not in
verify.true("oo" in "food")
verify.true("ox" not in "food")
verify.true("" in "food")
verify.true("" in "")
verify.fails(lambda: 1 in "", "requires string as left operand")
verify.fails(lambda: "" in 1, "unknown binary op: string in int")

# ==, !=
verify.eq("hello", "he" + "llo")
verify.ne("hello", "Hello")

# hash must follow java.lang.String.hashCode.
wanthash = {
    "": 0,
    "\0" * 100: 0,
    "hello": 99162322,
    "world": 113318802,
    "Hello, 世界!": 417292677,
}
gothash = {s: hash(s) for s in wanthash}
verify.eq(gothash, wanthash)

# TODO(adonovan): ordered comparisons

# string % tuple formatting
verify.eq("A" % (), "A")
verify.eq("A %d %x Z" % (123, 456), "A 123 1c8 Z")
verify.eq("A" % {'unused': 123}, "A")
verify.eq("A %(foo)d %(bar)s Z" % {"foo": 123, "bar": "hi"}, "A 123 hi Z")
verify.eq("%s %r" % ("hi", "hi"), 'hi "hi"')  # TODO(adonovan): use ''-quotation
verify.eq("%%d %d" % 1, "%d 1")
verify.fails(lambda: "%d %d" % 1, "not enough arguments for format string")
verify.fails(lambda: "%d %d" % (1, 2, 3), "too many arguments for format string")
verify.fails(lambda: "" % 1, "too many arguments for format string")

# %c
verify.eq("%c" % 65, "A")
verify.eq("%c" % 0x3b1, "α")
verify.eq("%c" % "A", "A")
verify.eq("%c" % "α", "α")
verify.fails(lambda: "%c" % "abc", "requires a single-character string")
verify.fails(lambda: "%c" % "", "requires a single-character string")
verify.fails(lambda: "%c" % 65.0, "requires int or single-character string")
verify.fails(lambda: "%c" % 10000000, "requires a valid Unicode code point")
verify.fails(lambda: "%c" % -1, "requires a valid Unicode code point")
# TODO(adonovan): more tests

# str.format
verify.eq("a{}b".format(123), "a123b")
verify.eq("a{}b{}c{}d{}".format(1, 2, 3, 4), "a1b2c3d4")
verify.eq("a{{b".format(), "a{b")
verify.eq("a}}b".format(), "a}b")
verify.eq("a{{b}}c".format(), "a{b}c")
verify.eq("a{x}b{y}c{}".format(1, x = 2, y = 3), "a2b3c1")
verify.fails(lambda: "a{z}b".format(x = 1), "keyword z not found")
verify.fails(lambda: "{-1}".format(1), "keyword -1 not found")
verify.fails(lambda: "{-0}".format(1), "keyword -0 not found")
verify.fails(lambda: "{+0}".format(1), "keyword \\+0 not found")
verify.fails(lambda: "{+1}".format(1), "keyword \\+1 not found")  # starlark-go/issues/114
verify.eq("{0000000000001}".format(0, 1), "1")
verify.eq("{012}".format(*range(100)), "12")  # decimal, despite leading zeros
verify.fails(lambda: "{0,1} and {1}".format(1, 2), "keyword 0,1 not found")
verify.fails(lambda: "a{123}b".format(), "tuple index out of range")
verify.fails(lambda: "a{}b{}c".format(1), "tuple index out of range")
verify.eq("a{010}b".format(0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10), "a10b")  # index is decimal
verify.fails(lambda: "a{}b{1}c".format(1, 2), "cannot switch from automatic field numbering to manual")
verify.eq("a{!s}c".format("b"), "abc")
verify.eq("a{!r}c".format("b"), r'a"b"c')
verify.eq("a{x!r}c".format(x = "b"), r'a"b"c')
verify.fails(lambda: "{x!}".format(x = 1), "unknown conversion")
verify.fails(lambda: "{x!:}".format(x = 1), "unknown conversion")
verify.fails(lambda: "{a.b}".format(1), "syntax x.y is not supported")
verify.fails(lambda: "{a[0]}".format(1), "syntax a\\[i\\] is not supported")
verify.fails(lambda: "{ {} }".format(1), "nested replacement fields not supported")
verify.fails(lambda: "{{}".format(1), "single '}' in format")
verify.fails(lambda: "{}}".format(1), "single '}' in format")
verify.fails(lambda: "}}{".format(1), "unmatched '{' in format")
verify.fails(lambda: "}{{".format(1), "single '}' in format")

# str.split, str.rsplit
verify.eq("a.b.c.d".split("."), ["a", "b", "c", "d"])
verify.eq("a.b.c.d".rsplit("."), ["a", "b", "c", "d"])
verify.eq("a.b.c.d".split(".", -1), ["a", "b", "c", "d"])
verify.eq("a.b.c.d".rsplit(".", -1), ["a", "b", "c", "d"])
verify.eq("a.b.c.d".split(".", 0), ["a.b.c.d"])
verify.eq("a.b.c.d".rsplit(".", 0), ["a.b.c.d"])
verify.eq("a.b.c.d".split(".", 1), ["a", "b.c.d"])
verify.eq("a.b.c.d".rsplit(".", 1), ["a.b.c", "d"])
verify.eq("a.b.c.d".split(".", 2), ["a", "b", "c.d"])
verify.eq("a.b.c.d".rsplit(".", 2), ["a.b", "c", "d"])
verify.eq("  ".split("."), ["  "])
verify.eq("  ".rsplit("."), ["  "])

# {,r}split on white space:
verify.eq(" a bc\n  def \t  ghi".split(), ["a", "bc", "def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".split(None), ["a", "bc", "def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".split(None, 0), ["a bc\n  def \t  ghi"])
verify.eq(" a bc\n  def \t  ghi".rsplit(None, 0), [" a bc\n  def \t  ghi"])
verify.eq(" a bc\n  def \t  ghi".split(None, 1), ["a", "bc\n  def \t  ghi"])
verify.eq(" a bc\n  def \t  ghi".rsplit(None, 1), [" a bc\n  def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".split(None, 2), ["a", "bc", "def \t  ghi"])
verify.eq(" a bc\n  def \t  ghi".rsplit(None, 2), [" a bc", "def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".split(None, 3), ["a", "bc", "def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".rsplit(None, 3), [" a", "bc", "def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".split(None, 4), ["a", "bc", "def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".rsplit(None, 4), ["a", "bc", "def", "ghi"])
verify.eq(" a bc\n  def \t  ghi".rsplit(None, 5), ["a", "bc", "def", "ghi"])

verify.eq(" a bc\n  def \t  ghi ".split(None, 0), ["a bc\n  def \t  ghi "])
verify.eq(" a bc\n  def \t  ghi ".rsplit(None, 0), [" a bc\n  def \t  ghi"])
verify.eq(" a bc\n  def \t  ghi ".split(None, 1), ["a", "bc\n  def \t  ghi "])
verify.eq(" a bc\n  def \t  ghi ".rsplit(None, 1), [" a bc\n  def", "ghi"])

# Observe the algorithmic difference when splitting on spaces versus other delimiters.
verify.eq("--aa--bb--cc--".split("-", 0), ["--aa--bb--cc--"])  # contrast this
verify.eq("  aa  bb  cc  ".split(None, 0), ["aa  bb  cc  "])  #  with this
verify.eq("--aa--bb--cc--".rsplit("-", 0), ["--aa--bb--cc--"])  # ditto this
verify.eq("  aa  bb  cc  ".rsplit(None, 0), ["  aa  bb  cc"])  #  and this

#
verify.eq("--aa--bb--cc--".split("-", 1), ["", "-aa--bb--cc--"])
verify.eq("--aa--bb--cc--".rsplit("-", 1), ["--aa--bb--cc-", ""])
verify.eq("  aa  bb  cc  ".split(None, 1), ["aa", "bb  cc  "])
verify.eq("  aa  bb  cc  ".rsplit(None, 1), ["  aa  bb", "cc"])

#
verify.eq("--aa--bb--cc--".split("-", -1), ["", "", "aa", "", "bb", "", "cc", "", ""])
verify.eq("--aa--bb--cc--".rsplit("-", -1), ["", "", "aa", "", "bb", "", "cc", "", ""])
verify.eq("  aa  bb  cc  ".split(None, -1), ["aa", "bb", "cc"])
verify.eq("  aa  bb  cc  ".rsplit(None, -1), ["aa", "bb", "cc"])
verify.eq("  ".split(None), [])
verify.eq("  ".rsplit(None), [])

verify.eq("localhost:80".rsplit(":", 1)[-1], "80")

# str.splitlines
verify.eq("\nabc\ndef".splitlines(), ["", "abc", "def"])
verify.eq("\nabc\ndef".splitlines(True), ["\n", "abc\n", "def"])
verify.eq("\nabc\ndef\n".splitlines(), ["", "abc", "def"])
verify.eq("\nabc\ndef\n".splitlines(True), ["\n", "abc\n", "def\n"])
verify.eq("".splitlines(), [])  #
verify.eq("".splitlines(True), [])  #
verify.eq("a".splitlines(), ["a"])
verify.eq("a".splitlines(True), ["a"])
verify.eq("\n".splitlines(), [""])
verify.eq("\n".splitlines(True), ["\n"])
verify.eq("a\n".splitlines(), ["a"])
verify.eq("a\n".splitlines(True), ["a\n"])
verify.eq("a\n\nb".splitlines(), ["a", "", "b"])
verify.eq("a\n\nb".splitlines(True), ["a\n", "\n", "b"])
verify.eq("a\nb\nc".splitlines(), ["a", "b", "c"])
verify.eq("a\nb\nc".splitlines(True), ["a\n", "b\n", "c"])
verify.eq("a\nb\nc\n".splitlines(), ["a", "b", "c"])
verify.eq("a\nb\nc\n".splitlines(True), ["a\n", "b\n", "c\n"])

# str.{,l,r}strip
verify.eq(" \tfoo\n ".strip(), "foo")
verify.eq(" \tfoo\n ".lstrip(), "foo\n ")
verify.eq(" \tfoo\n ".rstrip(), " \tfoo")
verify.eq(" \tfoo\n ".strip(""), "foo")
verify.eq(" \tfoo\n ".lstrip(""), "foo\n ")
verify.eq(" \tfoo\n ".rstrip(""), " \tfoo")
verify.eq("blah.h".strip("b.h"), "la")
verify.eq("blah.h".lstrip("b.h"), "lah.h")
verify.eq("blah.h".rstrip("b.h"), "bla")

# str.count
verify.eq("banana".count("a"), 3)
verify.eq("banana".count("a", 2), 2)
verify.eq("banana".count("a", -4, -2), 1)
verify.eq("banana".count("a", 1, 4), 2)
verify.eq("banana".count("a", 0, -100), 0)

# str.{starts,ends}with
verify.true("foo".endswith("oo"))
verify.true(not "foo".endswith("x"))
verify.true("foo".startswith("fo"))
verify.true(not "foo".startswith("x"))
verify.fails(lambda: "foo".startswith(1), "got int.*want string")

#
verify.true("abc".startswith(("a", "A")))
verify.true("ABC".startswith(("a", "A")))
verify.true(not "ABC".startswith(("b", "B")))
verify.fails(lambda: "123".startswith((1, 2)), "got int, for element 0")
verify.fails(lambda: "123".startswith(["3"]), "got list")

#
verify.true("abc".endswith(("c", "C")))
verify.true("ABC".endswith(("c", "C")))
verify.true(not "ABC".endswith(("b", "B")))
verify.fails(lambda: "123".endswith((1, 2)), "got int, for element 0")
verify.fails(lambda: "123".endswith(["3"]), "got list")

# start/end
verify.true("abc".startswith("bc", 1))
verify.true(not "abc".startswith("b", 999))
verify.true("abc".endswith("ab", None, -1))
verify.true(not "abc".endswith("b", None, -999))

# str.replace
verify.eq("banana".replace("a", "o", 1), "bonana")
verify.eq("banana".replace("a", "o"), "bonono")
# TODO(adonovan): more tests

# str.{,r}find
verify.eq("foofoo".find("oo"), 1)
verify.eq("foofoo".find("ox"), -1)
verify.eq("foofoo".find("oo", 2), 4)
verify.eq("foofoo".rfind("oo"), 4)
verify.eq("foofoo".rfind("ox"), -1)
verify.eq("foofoo".rfind("oo", 1, 4), 1)
verify.eq("foofoo".find(""), 0)
verify.eq("foofoo".rfind(""), 6)

# str.{,r}partition
verify.eq("foo/bar/wiz".partition("/"), ("foo", "/", "bar/wiz"))
verify.eq("foo/bar/wiz".rpartition("/"), ("foo/bar", "/", "wiz"))
verify.eq("foo/bar/wiz".partition("."), ("foo/bar/wiz", "", ""))
verify.eq("foo/bar/wiz".rpartition("."), ("", "", "foo/bar/wiz"))
verify.fails(lambda: "foo/bar/wiz".partition(""), "empty separator")
verify.fails(lambda: "foo/bar/wiz".rpartition(""), "empty separator")

verify.eq("?".join(["foo", "a/b/c.go".rpartition("/")[0]]), "foo?a/b")

# str.is{alpha,...}
def test_predicates():
    predicates = ["alnum", "alpha", "digit", "lower", "space", "title", "upper"]
    table = {
        "Hello, World!": "title",
        "hello, world!": "lower",
        "base64": "alnum lower",
        "HAL-9000": "upper",
        "Catch-22": "title",
        "": "",
        "\n\t\r": "space",
        "abc": "alnum alpha lower",
        "ABC": "alnum alpha upper",
        "123": "alnum digit",
        "ǄǇ": "alnum alpha upper",
        "ǅǈ": "alnum alpha",
        "ǅ ǈ": "title",
        "ǆǉ": "alnum alpha lower",
    }
    for str, want in table.items():
        got = " ".join([name for name in predicates if getattr(str, "is" + name)()])
        if got != want:
            verify.fail("%r matched [%s], want [%s]" % (str, got, want))

test_predicates()

# Strings are not iterable.
# ok
verify.eq(len("abc"), 3)  # len
verify.true("a" in "abc")  # str in str
verify.eq("abc"[1], "b")  # indexing

# not ok
def for_string():
    for x in "abc":
        pass

def args(*args):
    return args

verify.fails(lambda: args(*"abc"), "must be iterable, not string")  # varargs
verify.fails(lambda: list("abc"), "got string, want iterable")  # list(str)
verify.fails(lambda: tuple("abc"), "got string, want iterable")  # tuple(str)
verify.fails(lambda: set("abc"), "got string, want iterable")  # set(str)
verify.fails(lambda: set() | "abc", "unknown binary op: set | string")  # set union
verify.fails(lambda: enumerate("ab"), "got string, want iterable")  # enumerate
verify.fails(lambda: sorted("abc"), "got string, want iterable")  # sorted
verify.fails(lambda: [].extend("bc"), "got string, want iterable")  # list.extend
verify.fails(lambda: ",".join("abc"), "got string, want iterable")  # string.join
verify.fails(lambda: dict(["ab"]), "not iterable .*string")  # dict
verify.fails(for_string, "string value is not iterable")  # for loop
verify.fails(lambda: [x for x in "abc"], "string value is not iterable")  # comprehension
verify.fails(lambda: all("abc"), "got string, want iterable")  # all
verify.fails(lambda: any("abc"), "got string, want iterable")  # any
verify.fails(lambda: reversed("abc"), "got string, want iterable")  # reversed
verify.fails(lambda: zip("ab", "cd"), "not iterable: string")  # zip

# str.join
verify.eq(",".join([]), "")
verify.eq(",".join(["a"]), "a")
verify.eq(",".join(["a", "b"]), "a,b")
verify.eq(",".join(["a", "b", "c"]), "a,b,c")
verify.eq(",".join(("a", "b", "c")), "a,b,c")
verify.eq("".join(("a", "b", "c")), "abc")
verify.fails(lambda: "".join(None), "got NoneType, want iterable")
verify.fails(lambda: "".join(["one", 2]), "join: in list, want string, got int")

# TODO(adonovan): tests for: {,r}index

# str.capitalize
verify.eq("hElLo, WoRlD!".capitalize(), "Hello, world!")
verify.eq("por qué".capitalize(), "Por qué")
verify.eq("¿Por qué?".capitalize(), "¿por qué?")

# str.lower
verify.eq("hElLo, WoRlD!".lower(), "hello, world!")
verify.eq("por qué".lower(), "por qué")
verify.eq("¿Por qué?".lower(), "¿por qué?")
verify.eq("ǇUBOVIĆ".lower(), "ǉubović")
verify.true("ǆenan ǉubović".islower())

# str.upper
verify.eq("hElLo, WoRlD!".upper(), "HELLO, WORLD!")
verify.eq("por qué".upper(), "POR QUÉ")
verify.eq("¿Por qué?".upper(), "¿POR QUÉ?")
verify.eq("ǉubović".upper(), "ǇUBOVIĆ")
verify.true("ǄENAN ǇUBOVIĆ".isupper())

# str.title
verify.eq("hElLo, WoRlD!".title(), "Hello, World!")
verify.eq("por qué".title(), "Por Qué")
verify.eq("¿Por qué?".title(), "¿Por Qué?")
verify.eq("ǉubović".title(), "ǈubović")
verify.true("ǅenan ǈubović".istitle())
verify.true(not "Ǆenan Ǉubović".istitle())
verify.true("Élan Über Москва".istitle())
verify.eq("élan".title(), "Élan")
verify.true("élan".title().istitle())
verify.true(not "ÉLAN".istitle())

# method spell check
verify.fails(lambda: "".starts_with, "no .starts_with field.*did you mean .startswith")
verify.fails(lambda: "".StartsWith, "no .StartsWith field.*did you mean .startswith")
verify.fails(lambda: "".fin, "no .fin field.*.did you mean .find")


# removesuffix
verify.eq("Apricot".removesuffix("cot"), "Apri")
verify.eq("Apricot".removesuffix("Cot"), "Apricot")
verify.eq("Apricot".removesuffix("t"), "Aprico")
verify.eq("a".removesuffix(""), "a")
verify.eq("".removesuffix(""), "")
verify.eq("".removesuffix("a"), "")
verify.eq("Apricot".removesuffix("co"), "Apricot")
verify.eq("Apricotcot".removesuffix("cot"), "Apricot")

# removeprefix
verify.eq("Apricot".removeprefix("Apr"), "icot")
verify.eq("Apricot".removeprefix("apr"), "Apricot")
verify.eq("Apricot".removeprefix("A"), "pricot")
verify.eq("a".removeprefix(""), "a")
verify.eq("".removeprefix(""), "")
verify.eq("".removeprefix("a"), "")
verify.eq("Apricot".removeprefix("pr"), "Apricot")
verify.eq("AprApricot".removeprefix("Apr"), "Apricot")