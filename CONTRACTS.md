# VerseBench workload contracts v1.0

The [machine-readable registry](spec/workloads.json) provides input sizes and exact expected checksums. All indices are zero-based. Keep integer operations exact within binary64's safe integer range; use only binary fractions where specified. No external workload delegation, parallel kernel work, random fixtures, precomputed checksum, I/O inside the kernel, or forced garbage collection. Normal language/runtime optimization is permitted. Include allocation and fixture setup in kernel time; result serialization is outside kernel time and inside process-to-result timing. Representation and object lifetime differences must be disclosed.

| ID | Workload | Default input | Checksum |
|---|---|---:|---:|
| B01 | Integer arithmetic | 1,000,000 | -500000 |
| B02 | Function calls | 1,000,000 | 1499999500000 |
| B03 | Array operations | 100,000 | 14999950000 |
| B04 | Map operations | 10,000 | 25000000 |
| B05 | Object allocation | 100,000 | 20000400000 |
| B06 | Entity simulation | 10,000 × 60 | 12723750 |
| B07 | A* pathfinding | 128 × 128, 32 paths | 5312 |
| B08 | Mesh processing | 100,000 | 73885746 |
| B09 | Recursive calls | depth 20 | 6765 |
| B10 | Object graph | 10,000 | 99990000 |
| B11 | String processing | 10,000 | 5484604 |
| B12 | Dynamic dispatch | 100,000 | 5000100000 |
| B13 | Event dispatch | 10,000 × 8 | 400240000 |
| B14 | Spatial query | 10,000 × 32 | 12155831 |
| B15 | Behavior simulation | 1,000 × 60 | 186747 |
| B16 | Inventory simulation | 1,000 × 32 | 4275310 |

## Algorithms

**B01:** For each i from 0 through n−1, add i if even; otherwise subtract i.

**B02:** Call f(i)=3i+1 for each i from 0 through n−1, sum results. Normal inlining permitted; not isolated call latency.

**B03:** Create n integer entries initialized to i, change each to 3i+1, traverse and sum.

**B04:** Insert integer key i and value 3i+1; update even keys to value i; remove odd keys. Traverse surviving entries and return sum(values)+count. Use maps/dictionaries, not a substitute indexed array. Reconstruction, array-backed table keys and string-key adaptations are disclosed.

**B05:** Create groups of up to 1,000 four-field objects (i,i+1,i+2,i+3), retain all objects for each batch, traverse all fields, release batch references before the next batch. Sum all fields; include partial final batch. No forced GC; native destruction and managed lifetime are distinct representations.

**B06:** Each entity starts at (i/8,−i/8), velocity (1/4,−1/8). Update position by velocity for 60 ticks. Sum each x−y. Binary fractions are exact.

**B07:** 128×128 grid; cell blocked iff x%8=4 and y%16≠0. For q=0..31, start (0,(7q)%128), goal (127,(11q+17)%128). Four unit-cost neighbors right, down, left, up. Manhattan heuristic; binary min-heap lexicographic (f,h,cell_id), where cell_id=y×128+x. Insert improved g entries, skip stale entries on pop, stop when goal popped. No diagonals. Return sum of shortest distances (unreachable −1). Independent BFS oracle distances in path order: 144, 148, 152, 156, 160, 164, 168, 172, 176, 180, 184, 194, 190, 186, 182, 178, 174, 170, 166, 220, 224, 228, 150, 146, 142, 140, 134, 136, 136, 132, 140, 140. Correctness edge cases: start=goal, blocked route, equal-cost paths.

**B08:** n≥3. Vertex i=(i%256, floor(i/256)%256, i%17); transform to (2x+1,y/2−2,z+3). Generate n−2 indexed triangles (0,i,i+1), i=1..n−2. Traverse triangle indices and sum transformed x+2y+z for each referenced vertex, including repeats of vertex zero. No engine mesh API or vectorized native helper.

**B09:** Naive binary Fibonacci recursion, fib(0)=0, fib(1)=1, no memoization. Input is recursion depth.

**B10:** Create n reference nodes id i, two links to (i+1)%n and (i+7)%n. Traverse both links from every node, sum target ids, release roots. Cyclic GC, explicit edge release and native ownership have different lifetime semantics.

**B11:** Build valid ASCII item:<i%1000>:<i%97> for each i. Parse both decimal fields and return their sum plus one per record. Only generated valid inputs; not malformed-input parser performance.

**B12:** Four receiver types selected by i%4, common apply(i) returns i+k for receiver k=0..3. Invoke through common dispatch interface, sum outputs. Normal optimization permitted, no source switch replacement for dispatch.

**B13:** Eight callbacks registered in order; each adds payload i plus its listener id to its own accumulator. Dispatch all events in registration order. Sum independent accumulators after dispatch. Do not replace dispatch with aggregate arithmetic.

**B14:** Uniform 2D grid buckets width 8; point i=(i%256,floor(i/256)%256). 32 queries centered ((13q)%256,(29q)%256), radius 12 inclusive squared distance. Scan intersecting buckets; sum matching point ids plus one. Distinct IDs at same position retained. Oracle brute-force distance scan.

**B15:** 60 synchronous ticks. Agent starts energy=i%101,state=0. Each tick if energy<20 state=2, elif energy≥80 state=1, else retain state. State 0 consumes 1, state 1 consumes 3, state 2 restores 5. Clamp energy to 0..100. Return sum energy+101×state.

**B16:** n inventories of sixteen item keys; initial quantity (i+k)%8. For rounds r=0..31, transfer unit of item r%16 from inventory i to (i+1)%n if source positive, i in ascending order. Return sum quantity×(1+i%17)×(1+k), checking per-item quantity conservation; self-transfer (n=1) obeys same contract. Sequential order must be preserved.

The default size/checksum table is exhaustive; B09–B16 additional small and large scale fixtures are in the machine-readable registry. Representation variants are documented alongside measured profiles in the result manifest.
