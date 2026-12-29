# `get` returns None for a name that is not there. In `types/`, the checker allows this addition, because it is right
# for one of the two types. Here, it must be right for both.

def next_port(ports: dict[str, int], name: str) -> int:
    return ports.get(name) + 1

#> types_required/refused/may_be_wrong.star:5:28: unknown binary op: (int | None) + int
