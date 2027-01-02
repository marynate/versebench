# Reproduce the results

## Requirements

Use Python 3.10 or later for the optional launcher. Install each runtime independently; the repository has only benchmark source and static results. For the exact published runtime versions, configuration and representation per workload, expand Methodology in [the results](docs/index.html). Exact recorded subject executable SHA-256 and source SHA-256 are in [the fingerprints](spec/fingerprints.json). A different binary may still pass the checksum, but is a different runtime build. Do not infer build equivalence from a version string. Source fingerprints cover the published runnable files; for generated Verse entries that means the Windows CRLF script, including its entry wrapper. The Python B09–B16 source has a normalized module docstring only; all executable statements are unchanged. Its measured and published source hashes are recorded separately.

UE6 Verse VM and UE6 Verse BPVM require the corresponding authorized Windows Shipping builds of VerseCLRVM and VerseCLR from Unreal Engine source. They are not distributed here. UE6 Verse BPVM is Verse's Blueprint VM backend, not execution of Unreal Blueprint graphs. Use the native CLI provided by a legally obtained engine build. Verse Standalone is an independently built compiler/VM; use its Shipping executable. AngelScript requires a CLI supporting the standard array, string and dictionary add-ons, print, getCommandLineArgs and formatFloat (the result snapshot used asrun-headless 2.39.0). Godot is run headless.

## Execute

```sh
python run.py --verify-sources
python run.py --list
python run.py --runtime python --workload B01 --exe python
python run.py --runtime node --workload B05 --exe node
python run.py --runtime lua54 --workload B04 --exe lua
python run.py --runtime gdscript --workload B06 --exe godot
python run.py --runtime angelscript --workload B02 --exe asrun-headless
python run.py --runtime verse-standalone --workload B03 --exe verse
python run.py --runtime verse-vm --workload B03 --exe VerseCLRVM-Win64-Shipping.exe
python run.py --runtime verse-bpvm --workload B03 --exe VerseCLR-Win64-Shipping.exe
python run.py --runtime python --workload B09 --scale small --exe python
```

Use `--describe` with a workload and profile to inspect the exact source/arguments and expected checksum without executing. The launcher checks each output against the independent workload checksum, separates warmup and measured samples, and records the exact executable hash. It does not discover SDK installations or download dependencies. B01–B08 have fixed default fixtures in the launcher; B09–B16 also have small and large fixtures. The compiled sources and several script ports also support different input sizes directly for correctness tests. B07 has a fixed grid and path set.

### C++ / C#

Open an x64 Visual Studio 2022 Developer Command Prompt in the repository. Use MSVC C++17, /O2, /MT, /EHsc, /DNDEBUG and the .NET 10 SDK with runtime 10.0.12 to match the optimized build configuration used for the snapshot.

```bat
mkdir build
cl /nologo /std:c++17 /O2 /MT /EHsc /DNDEBUG implementations\cpp\kernel.cpp /Fo:build\kernel.obj /Fe:build\benchmark.exe
cl /nologo /std:c++17 /O2 /MT /EHsc /DNDEBUG implementations\cpp\extended.cpp /Fo:build\extended.obj /Fe:build\extended.exe
dotnet build implementations\csharp\Benchmark.csproj -c Release --no-incremental -o build\csharp --artifacts-path build\dotnet-core -p:NuGetAudit=false --ignore-failed-sources
dotnet build implementations\csharp-extended\Extended.csproj -c Release --no-incremental -o build\csharp-extended --artifacts-path build\dotnet-extended -p:NuGetAudit=false --ignore-failed-sources
python run.py --runtime cpp --workload B01 --exe build\benchmark.exe
python run.py --runtime cpp --workload B09 --exe build\extended.exe
python run.py --runtime csharp --workload B01 --exe build\csharp\Benchmark.exe
python run.py --runtime csharp --workload B09 --exe build\csharp-extended\Extended.exe
```

Build your own binaries; an independently built binary may differ byte-for-byte even with equivalent source and flags. Do not use debug binaries for performance comparisons.

### Direct-source examples

```sh
python -B implementations/python/kernel.py B01 1000000
node implementations/node/core_extra.js B02 1000000
lua -E implementations/lua/kernel.lua B04 10000
godot --headless --script implementations/gdscript/kernel.gd -- B06 10000
asrun-headless implementations/angelscript/pathfinding.as checksum
VerseCLRVM-Win64-Shipping.exe --nolog --open=implementations/verse-clr/probe.verse --target=B01
```

The scale launcher appends the language-specific Verse entry wrapper before timing, with input setup inside the workload. It does not change the algorithm. The supplied Python/Lua/AngelScript repeated-execution supports and native host sources are available for independent in-process experiments, but no in-process performance numbers are published in this snapshot. These optional host sources require their separately installed SDK headers/libraries and are not needed for the process-to-result launcher.

## Measurement methodology

The published results are controlled process-to-result medians, not isolated loop or VM throughput. They include process startup, compilation if applicable, runtime initialization, workload and output. The controlled campaign performed three independent batches, five warmup invocations and twenty measured invocations per profile per batch, with seeded interleaving of runtime invocations. Each group therefore contains 60 measured samples. CPU preflight must have average at most 15% and P95 at most 30%, with no competing build/benchmark detected. CPU monitoring includes the measured process; it cannot prove absence of every short-lived background task. Source and executable fingerprints, exact checksum and recorded build provenance were checked. All measured samples contribute to the median, P10, P90 and median absolute deviation. Workload-specific axes are independent; there is no aggregate score.

The launcher can reproduce the same work and process timing boundary:

```sh
python run.py --runtime python --workload B01 --exe python --batches 3 --warmups 5 --samples 20
```

It executes a single profile at a time and does not implement controlled CPU admission or profile interleaving. Its output is explicitly an independent local reproduction, not a qualified timing campaign. For controlled comparisons, use an equivalent quiet machine, the same admitted workload/profile/cohort, verify the actual runtime and workload identities, implement the admission and interleaving protocol, disclose CPU/OS and compiler version, keep raw measurements, and report distributions. The source snapshot records Windows 11; the CPU model is not available in the published measurement records. Hardware, runtime optimization, data representation and process overhead differ; treat the results as specific runtime/build observations.

All B01–B16 have controlled measured data in this snapshot. No invented, extrapolated or unqualified performance values are included.
