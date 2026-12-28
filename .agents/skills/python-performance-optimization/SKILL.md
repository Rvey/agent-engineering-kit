---
name: python-performance-optimization
description: "Profile and optimize Python code: pick the right profiler, fix the biggest cause, prove the gain. Use when Python code is slow, uses too much CPU or memory, or leaks."
---

# Python Performance Optimization

Adapted from wshobson/agents (MIT). The general loop, including noise, keep or revert, and guards, is in `performance-optimization`; this skill covers the Python-specific part.

## Workflow

1. **Baseline.** Write one command that reproduces the slow case with realistic data. Record several runs. Use `time.perf_counter()` or `python -m timeit`, never `time.time()`.
2. **Profile that command** with the tool that fits the symptom (table below). Name the biggest cause with its share of time or memory.
3. **Fix that one cause.** Check in this order: do less work (algorithm, N+1 queries, repeated I/O), then a better data structure, then batching or caching, then vectorized or native code, then parallelism.
4. **Re-measure with the same command.** Keep the change only if it is clearly faster than the run-to-run spread and the tests pass; otherwise revert it.

| Symptom | Tool |
|---|---|
| Slow script or test | Python 3.15+: `python -m profiling.sampling run --flamegraph script.py`. Older: `py-spy record -o profile.svg -- python script.py` |
| Slow live process | 3.15+: `python -m profiling.sampling attach <pid>`, run with the same Python minor version as the target. Older: `py-spy dump --pid <pid>` or `py-spy top --pid <pid>`. Both usually need elevated permissions; ask before using them on a production host |
| Need exact call counts | `python -m cProfile -o out.prof script.py` (in 3.15+ an alias of `profiling.tracing`) |
| One hot function, unclear line | `line_profiler` |
| Memory growth or leak | `tracemalloc` snapshots compared before and after; `memray` when native allocations matter |

## Python-specific traps

- Threads speed up I/O waits, not pure-Python CPU work on a standard GIL build. Use processes for that.
- `sys.getsizeof` is shallow: it leaves out an instance's `__dict__` and referenced objects.
- `lru_cache(maxsize=None)` never evicts, and caching a method keeps its instances alive.
- Tracing profilers inflate small, frequently called functions. Confirm a win with a plain timing run.

Worked examples: `references/details.md` (profilers, common patterns) and `references/advanced-patterns.md` (NumPy, multiprocessing, async, tracemalloc). Open only the section you need.

## Verification

- Before and after numbers from the same command, with the spread.
- The profile that named the cause.
- Tests for the changed code pass.
