def run(n):
    kept = []
    for i in range(n):
        kept.append(i * 2)
    evens = [x + 1 for x in kept if x % 4 == 0]
    total = 0
    for i in range(len(evens)):
        total += evens[i]
    for a, b in zip(kept, evens):
        total += a - b
    return total + len(sorted(evens, reverse = True)) + max(kept)

[run(20000) for _ in range(15)]
