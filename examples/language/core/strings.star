# A string cannot change. A method such as `upper` returns a new string.

# Single and double quotes mean the same. Three quotes allow several lines, and `r` turns off the escapes.
print('it is "quoted"', "it's quoted")
#> it is "quoted" it's quoted
print("""two
lines""")
#> two
#> lines
print(r"C:\new", "tab:\t|", "\x41 \u00e9 \U0001f426")
#> C:\new tab:	| A é 🐦

# Two literals side by side are an error, so join them with `+`. Strings are UTF-8, and `len`, an index and a slice
# count bytes.
name = "alondra"
print(name + "!", "-" * 10, "lon" in name, len(name))
#> alondra! ---------- True 7
print(name[0], name[-1], name[1:4], name[:3], name[::-1])
#> a a lon alo ardnola

# `%` formats a value, or a tuple of values.
print("%s has %d wings" % ("a lark", 2))
#> a lark has 2 wings
print("%r is %x in hexadecimal and %o in octal" % ("n", 255, 8))
#> "n" is ff in hexadecimal and 10 in octal
print("%f %e %g, 100%%" % (2.5, 2.5, 2.5))
#> 2.500000 2.500000e+00 2.5, 100%
print("%c%c" % (72, "i"))
#> Hi
print("%(host)s:%(port)d" % {"host": "example.com", "port": 443})
#> example.com:443

# `format` takes values in order, by number or by name. `!r` writes the value as `repr` does.
print("{} and {}".format("one", 2))
#> one and 2
print("{1} before {0}, {name!r}".format("a", "b", name = "c"))
#> b before a, "c"
print("{{}} is a pair of braces".format())
#> {} is a pair of braces

# `str` gives the text of a value, and `repr` gives it as you would write it in a file.
print(str("a\n") == "a\n", repr("a\n"), str(["a", 1, None]))
#> True "a\n" ["a", 1, None]

# Split and join.
print("a,b,,c".split(","), "a,b,c".split(",", 1), "a,b,c".rsplit(",", 1))
#> ["a", "b", "", "c"] ["a", "b,c"] ["a,b", "c"]
print("  many   spaces ".split(), "one\ntwo\n".splitlines(), "one\ntwo\n".splitlines(True))
#> ["many", "spaces"] ["one", "two"] ["one\n", "two\n"]
print("key=value=x".partition("="), "key=value=x".rpartition("="))
#> ("key", "=", "value=x") ("key=value", "=", "x")
print("/".join(["usr", "local", "bin"]))
#> usr/local/bin

# Remove text from the ends. `strip` removes any of the given characters, and `removeprefix` removes one exact text.
print(repr("  a ".strip()), repr("  a ".lstrip()), repr("  a ".rstrip()), "xxaxy".strip("xy"))
#> "a" "a " "  a" a
print("www.example.com".removeprefix("www."), "photo.png".removesuffix(".png"))
#> example.com photo

# Search and replace. `find` returns -1 for a text that is not there, and `index` fails.
print("banana".find("an"), "banana".rfind("an"), "banana".find("x"))
#> 1 3 -1
print("banana".index("n"), "banana".rindex("n"), "banana".count("an"))
#> 2 4 2
print("banana".replace("a", "o"), "banana".replace("a", "o", 1))
#> bonono bonana
print("photo.png".startswith("photo"), "photo.png".endswith((".png", ".jpg")))
#> True True

# Upper and lower case.
print("aLONDRA".lower(), "alondra".upper(), "aLONDRA".capitalize(), "the lark".title())
#> alondra ALONDRA Alondra The Lark
print("abc".islower(), "ABC".isupper(), "The Lark".istitle())
#> True True True
print("abc".isalpha(), "42".isdigit(), "abc42".isalnum(), " \n".isspace())
#> True True True True

# A string is not iterable. `codepoints` and `codepoint_ords` give its characters and their numbers. `elems` and
# `elem_ords` do the same for its bytes.
print(list("añb".codepoints()), list("añb".codepoint_ords()))
#> ["a", "ñ", "b"] [97, 241, 98]
print(len("añb"), list("añb".elem_ords()))
#> 4 [97, 195, 177, 98]
print(list("abc".elems()))
#> ["a", "b", "c"]
print(ord("ñ"), chr(241))
#> 241 ñ

# `hash` gives a text the same number in every run.
print(hash("alondra"))
#> -908620279

# A bytes value holds bytes that need not be text.
data = b"\x00\xffab"
print(repr(data), len(data), data[1], repr(data[2:]), list(data.elems()))
#> b"\x00\xffab" 4 255 b"ab" [0, 255, 97, 98]
print(bytes("ñ"), bytes([104, 105]), str(b"hi"))
#> ñ hi hi
