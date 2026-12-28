# `ports.get("htps")` returns None instead.

ports = {"http": 80, "https": 443}
print(ports["htps"])
#> core/failures/missing_key.star:4:12: key "htps" not in dict
#>   core/failures/missing_key.star:4:12: in <toplevel>
