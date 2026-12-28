def run(n):
    lines = []
    for i in range(n):
        lines.append("host-%d.example.com:%s" % (i, "up" if i % 2 else "down"))
    text = "\n".join(lines)
    count = 0
    for line in text.split("\n"):
        name, state = line.split(":")
        if state == "up" and name.startswith("host-") and name.endswith(".com"):
            count += len(name.replace("example", "internal").upper())
        count += len("{}/{}".format(name, state))
    return count

[run(5000) for _ in range(20)]
