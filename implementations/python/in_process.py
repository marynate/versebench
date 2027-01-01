"""Repeat existing workload functions in one interpreter."""
import json
import sys
import time
import kernel
import core_extra
import gameplay_extra

wid, raw, warmups, samples = sys.argv[1:]
n, warmups, samples = map(int, (raw, warmups, samples))
if wid in ('B01', 'B03', 'B06'):
    execute = lambda: kernel.run(wid, n)
elif wid in ('B02', 'B04', 'B05'):
    execute = lambda: core_extra.run(wid, n)
elif wid == 'B07':
    execute = lambda: gameplay_extra.path('checksum')[0]
elif wid == 'B08':
    execute = lambda: gameplay_extra.mesh(n)
else:
    raise ValueError(wid)
records = []
for _ in range(warmups + samples):
    start = time.perf_counter_ns()
    value = execute()
    records.append([time.perf_counter_ns() - start, value])
print(json.dumps(records, allow_nan=False))
