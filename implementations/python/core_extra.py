import json
import sys


def f(x):
    return 3*x+1


class Record:
    def __init__(self, i):
        self.a, self.b, self.c, self.d = i, i+1, i+2, i+3


def run(wid, n):
    total = 0
    if wid == "B02":
        for i in range(n):
            total += f(i)
    elif wid == "B04":
        values = {}
        for i in range(n):
            values[i] = 3*i+1
        for i in range(0, n, 2):
            values[i] = i
        for i in range(1, n, 2):
            del values[i]
        for value in values.values():
            total += value+1
    elif wid == "B05":
        for start in range(0, n, 1000):
            batch = [Record(i) for i in range(start, min(start+1000, n))]
            for r in batch:
                total += r.a+r.b+r.c+r.d
            del batch
    else:
        raise ValueError(wid)
    return total


if __name__ == "__main__":
    n = int(sys.argv[2])
    if not 1 <= n <= 1000000:
        raise ValueError("invalid size")
    print(json.dumps(run(sys.argv[1], n)))
