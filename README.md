<h1><picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/versebench-lockup-dark.svg">
  <img src="assets/versebench-lockup-light.svg" alt="VerseBench" height="48">
</picture></h1>

A reproducible benchmark suite for Verse and game scripting languages.

[VerseStandalone](https://github.com/marynate/verse-standalone)

[Benchmark website](https://marynate.github.io/versebench/) · [Workload contracts](CONTRACTS.md) · [Run the benchmarks](REPRODUCE.md)

[![VerseBench controlled benchmark results](docs/benchmark-results.svg)](docs/index.html)

The January 1, 2027 (UTC) snapshot contains all 16 workloads (B01–B16), comparing ten runtime profiles. The chart shows eight selected workloads; the website shows all 16. Values are whole-process elapsed milliseconds, not pure VM execution time.

## Run a workload

Install a supported runtime separately and supply its executable. Python 3.10+ is used only as the optional benchmark launcher.

```sh
python run.py --verify-sources
python run.py --runtime python --workload B01 --exe python
python run.py --runtime node --workload B05 --exe node
```

See [reproduction instructions](REPRODUCE.md) for all runtime commands, optimized native builds and exact source/runtime identity. No combined language ranking is calculated.

VerseBench is independent and is not an official Epic Games product. Runtime SDKs and binaries are not included. All third-party tools remain subject to their own licenses.

**License:** [MIT](LICENSE), for the VerseBench source and documentation.
