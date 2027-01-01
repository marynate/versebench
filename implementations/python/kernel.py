import json
import sys
import time

def run(workload, n):
    if workload == "B01":
        total = 0
        for i in range(n):
            if i % 2 == 0:
                total += i
            else:
                total -= i
        return total
    if workload == "B03":
        values = [i for i in range(n)]
        for i in range(n):
            values[i] = 3 * values[i] + 1
        total = 0
        for value in values:
            total += value
        return total
    if workload == "B06":
        entities = [[i / 8, -i / 8, .25, -.125] for i in range(n)]
        for _ in range(60):
            for e in entities:
                e[0] += e[2]
                e[1] += e[3]
        total = 0.0
        for e in entities:
            total += e[0] - e[1]
        return total
    raise ValueError(workload)

if __name__ == "__main__":
    n = int(sys.argv[2])
    if not 1 <= n <= 1000000:
        raise ValueError("size outside contract")
    if len(sys.argv) == 5:
        warmups, samples = map(int, sys.argv[3:5])
        records = []
        for _ in range(warmups + samples):
            start = time.perf_counter_ns()
            value = run(sys.argv[1], n)
            records.append([time.perf_counter_ns() - start, value])
        print(json.dumps(records))
    else:
        print(json.dumps(run(sys.argv[1], n)))
