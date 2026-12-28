def run(n):
    xs = [0.0, 4.84, 8.34, 12.89, 15.37]
    vs = [0.0, 0.6, -1.01, 1.08, 0.97]
    ms = [39.47, 0.037, 0.011, 0.0017, 0.002]
    for _ in range(n):
        for i in range(5):
            for j in range(i + 1, 5):
                d = xs[i] - xs[j]
                f = 0.01 / (d * d + 0.1)
                vs[i] -= d * ms[j] * f
                vs[j] += d * ms[i] * f
        for i in range(5):
            xs[i] += 0.01 * vs[i]
    return xs

run(20000)
