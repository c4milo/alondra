# `port` can be None, and no test comes before the addition.

def next_port(port: int | None) -> int:
    return port + 1

#> types/refused/missing_value.star:4:17: unknown binary op: (int | None) + int
