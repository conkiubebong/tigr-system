# tigr-system

Bounded, pure-Tigr host snapshot parsers inspired by Rust `sysinfo` and Go
`gopsutil`. Feed it Linux, Windows or macOS host snapshot text to read supported memory and load counters. It never executes commands, opens files, inspects other
processes or performs network access; platform adapters remain application-owned.

## Capabilities

Install `tigr-system` with `daomai install tigr-system` and import `system`. There are no external module dependencies. Release verification covers Windows x64 and Linux x64.

| Task | Public API | Source |
| --- | --- | --- |
| Read Linux host memory, load averages, task counts and CPU ticks | `parse_linux_meminfo`, `parse_linux_loadavg`, `parse_linux_cpu_stat` | `system.tg` |
| Read a captured Windows host memory and load snapshot | `parse_windows_key_values` | `system.tg` |
| Estimate available macOS memory from page counts and read total memory | `parse_macos_vm_stat`, `parse_macos_sysctl` | `system.tg` |
| Combine memory, load and CPU fields into one report | `SystemSnapshot`, `merge_snapshots` | `system.tg` |

Pass captured text from the application. Supply the actual page size for `vm_stat` inputs. Zero may indicate missing data or a true zero. macOS parsing is tested using fixture text.

## Install and example

```sh
daomai install tigr-system
```

The distribution exposes `system.tg` as `system` and has no module dependencies.
Save this as `app.tg` and run `daomai run app.tg`:

```tigr
from system import SystemSnapshot, parse_linux_meminfo

snapshot: SystemSnapshot = parse_linux_meminfo("MemTotal: 2048 kB\nMemAvailable: 512 kB\n")
print(snapshot.available_memory)
```

This prints `524288`. To run fixture tests in a source checkout, use `daomai run --strict --path . tests/system_probe.tg`. Release verification covers Windows and Linux x64. macOS parsers are exercised with fixture text on those hosts.

Licensed under [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE).

## API reference

Import each symbol with `from system import <name>`.

| API | Behavior |
| --- | --- |
| `SystemSnapshot()` | Create a zero-initialized snapshot with memory in bytes, CPU tick counters, load fields in thousandths and a task count. Zero can mean missing input or a true zero. `error_line` is reserved and is not populated by these parsers. |
| `parse_linux_meminfo(source)` | Read `MemTotal` and `MemAvailable` and convert the memory quantities to bytes. |
| `parse_linux_loadavg(source)` | Read the 1-, 5- and 15-minute load averages in thousandths and the total task count from the fourth field. |
| `parse_linux_cpu_stat(source)` | Read user and system ticks from the aggregate `cpu` line. Supply a complete record containing both counters. |
| `parse_windows_key_values(source)` | Read `TotalVisibleMemorySize` and `FreePhysicalMemory` in KiB, converting to bytes. Store `LoadPercentage` as a fraction in thousandths in `load1_milli`. |
| `parse_macos_vm_stat(source, page_size)` | Estimate available memory as free, inactive and speculative pages times the supplied page size in bytes. |
| `parse_macos_sysctl(source)` | Read `hw.memsize` as a byte count from colon- or equals-separated text. |
| `merge_snapshots(memory, load, cpu)` | Copy memory fields from `memory`, load and task fields from `load`, and CPU tick fields from `cpu`. |


## Module map

See [MODULE_MAP.md](MODULE_MAP.md) for source ownership, public API signatures and import/dependency edges.

