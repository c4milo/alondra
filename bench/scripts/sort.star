def run(n):
    seed = 12345
    values = []
    for _ in range(n):
        seed = (seed * 1103515245 + 12345) % 2147483648
        values.append(seed)
    def by_low(x):
        return x % 1000
    return len(sorted(values)) + len(sorted(values, key = by_low)) + len(sorted([
        str(v)
        for v in values
    ]))

[run(10000) for _ in range(6)]
