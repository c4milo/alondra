# `regex` searches a text for a regular expression. The host of this example defines it. Another host can leave it out.
# Write a pattern as a raw string, such as r"\d", so that each `\` reaches it.

# `search` gives the first match, or None.
match = regex.search(r"\d+", "web-12 and web-34")
print(match.text, match.start, match.end)
#> 12 4 6
print(regex.search(r"\d+", "web"))
#> None

# A part of the pattern in parentheses is a group. `groups[0]` is the whole match.
address = regex.search(r"^(?P<host>[a-z.]+):(\d+)$", "db.example.com:5432")
print(address.groups)
#> ["db.example.com:5432", "db.example.com", "5432"]
print(address.named["host"])
#> db.example.com

# `search_all` gives all matches.
print([zone.text for zone in regex.search_all("[a-z]+-[0-9]", "us-1, eu-2")])
#> ["us-1", "eu-2"]

# `sub` replaces each match. `\1` stands for the first group, and `\g<name>` for the group with that name.
print(regex.sub(r"(\w+)=(?P<value>\w+)", r"\g<value>=\1", "a=1 b=2"))
#> 1=a 2=b

# `split` gives the parts between the matches.
print(regex.split(r"\s*[,;]\s*", "a , b;c"))
#> ["a", "b", "c"]

# `(?i)` ignores case.
def is_name(text):
    return bool(regex.search("(?i)^[a-z][a-z0-9-]*$", text))

print(is_name("Web-1"), is_name("1-web"))
#> True False

# An offset counts bytes, as an index of a string does. `é` has two.
drink = regex.search("con", "café con leche")
print(drink.start, "café con leche"[drink.start:drink.end])
#> 6 con
