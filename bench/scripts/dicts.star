def run(n):
    names = ["key" + str(i) for i in range(n)]
    counts = {}
    for turn in range(10):
        for name in names:
            counts[name] = counts.get(name, 0) + turn
    total = 0
    for name, count in counts.items():
        if name in counts:
            total += count
    small = {i: i * i for i in range(n)}
    for i in range(n):
        total += small[i]
    return total

[run(5000) for _ in range(8)]
