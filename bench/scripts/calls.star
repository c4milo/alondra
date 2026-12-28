def add(x, y):
    return x + y

def scale(x, factor = 2, offset = 0):
    return x * factor + offset

def run(n):
    total = 0
    for i in range(n):
        total = add(total, scale(i, offset = 1))
    return total

run(1000000)
