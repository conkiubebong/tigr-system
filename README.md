# tigr-system

Host information for Tigr on Windows and Linux: host name, logical CPU count and available parallelism, memory and swap, uptime and boot time, OS name and version, kernel version, architecture, machine id and load. Pure parsers (Linux `/proc`, os-release, cgroups, GUIDs) are in `system`; two adapters read the host through the operating system.

## Capabilities

Install with `daomai install tigr-system`. Imports: `system` (pure, no I/O), `system_windows` and `system_linux` (adapters; import one per program). No module dependencies. Verified targets: Windows x64 and Linux x64 (Debian in WSL, built with `--target linux-x64`).

| Task | Public API | Source |
| --- | --- | --- |
| Whole host in one call | `host_info()` returning `HostInfo` (hostname, os_name, os_version, kernel_version, arch, machine_id, cpu_count, available_parallelism, memory, swap, uptime_ms, boot_unix_seconds, load) | `system_windows.tg`, `system_linux.tg` |
| Host name | `hostname()` | adapters |
| CPUs | `cpu_count()` (all online logical CPUs), `available_parallelism()` (affinity, lowered by the cgroup CPU limit on Linux), `cpu_times()` | adapters |
| Memory | `memory()` returning `SystemSnapshot` (total, available, free, swap) | adapters |
| Time since boot | `uptime_ms()`, `boot_unix_seconds()` | adapters |
| OS and machine | `os_name()`, `os_version()`, `kernel_version()`, `arch()`, `machine_id()`; Linux also `os_release()`, `kernel_release()`; Windows also `windows_version()`, `os_product_name()` | adapters |
| Load average | `load_average()` (Linux; Windows has none and returns zeros) | adapters |
| Parse captured text | `parse_linux_meminfo`, `parse_linux_loadavg`, `parse_linux_cpu_stat`, `parse_linux_uptime`, `parse_linux_cpuinfo_count`, `parse_cpu_list`, `parse_cgroup_cpu_max`, `parse_cgroup_v1_cpu`, `limit_parallelism`, `parse_os_release`, `parse_machine_id`, `normalize_guid`, `normalize_arch`, `arch_from_windows`, `windows_name`, `parse_macos_vm_stat`, `parse_macos_sysctl`, `parse_windows_key_values` (legacy), `merge_snapshots` | `system.tg` |

```tigr
from system_linux import host_info, HostInfo   # on Windows: from system_windows import ...

h: HostInfo = host_info()
print(h.hostname, h.cpu_count, h.total_memory)
```

Build for Linux with `daomai build app.tg -o app --target linux-x64`. Memory is in bytes, load in thousandths, uptime in milliseconds, CPU ticks in 1/100 s. Zero or "" means the value is unavailable.

## Design

- **Pure core, thin adapters.** Every decision about text (meminfo estimate, cpu lists, cgroup quota, os-release quoting, id validation) is in `system` and is tested with fixtures on both targets. Adapters only call the OS and feed the parsers.
- **Two adapters, never imported together.** A Windows executable that declares `libc.so.6` does not load, and a Linux ELF that declares a kernel32 function stops at start (compiler 0.2.4). The adapters have the same function names, so only the import line changes.
- **No child processes.** The Windows adapter calls kernel32, ntdll and advapi32 directly (`GetComputerNameExW`, `GlobalMemoryStatusEx`, `GetActiveProcessorCount`, `GetTickCount64`, `RtlGetVersion`, `RegGetValueW`); `wmic` no longer exists on current Windows 11. `RtlGetVersion` gives the real version (no manifest lie), and build 22000 or later is reported as Windows 11 (the registry `ProductName` still says Windows 10; `os_product_name()` returns it as is).
- **available_parallelism like Rust.** Linux: `sched_getaffinity` lowered to the cgroup v2 `cpu.max` (every ancestor) or cgroup v1 CFS quota, rounded up, minimum 1. Windows: processors in the process affinity mask of its processor group. `cpu_count()` counts all online logical CPUs (all processor groups on Windows); on a machine with more than 64 processors the two differ.
- **Machine id.** Linux `/etc/machine-id` (32 hex, validated), Windows `MachineGuid`. These ids are stable per installation and must not be sent to third parties as is; hash them with an application-specific key first (see machine-id(5)).
- Windows swap is estimated as commit limit minus physical memory. Windows uptime comes from `GetTickCount64` and does not count hibernation.
- Buffers on Linux come from libc `calloc` and are passed as `int` addresses, because the Linux build of compiler 0.2.4 has no `mem.alloc` and crashes on `list[u8]` extern arguments (see tigr-serial).

## Test

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai path\to\daomai.exe] [-NoWsl]
```

Runs 50 pure fixture checks (`tests/test_parsers.tg`) on Windows (`daomai run --strict`) and as a `linux-x64` build in WSL Debian, the legacy probe, and adapter smoke tests on both (`tests/smoke_windows.tg`, `tests/smoke_linux.tg`) compared with ground truth read at test time: .NET and CIM on Windows (host name, logical processors, physical memory, OS version, `MachineGuid`, boot time) and `hostname`, `nproc`, `uname`, `/etc/machine-id`, `/etc/os-release`, `/proc` on Linux: 28 comparisons. Last run: 50 + 50 fixture checks, 28 comparisons, 0 failures. macOS parsers are tested with fixture text only; there is no macOS adapter.

## Origin

Implemented from the specifications and platform documentation: proc(5), os-release(5), machine-id(5), the Linux cgroup v2 documentation, and the Microsoft Win32 documentation. Names and behaviour were chosen after the Rust crates `sysinfo`, `hostname`, `machine-uid` and `num_cpus` / `std::thread::available_parallelism` and Go `gopsutil` and `machineid`; no code was copied from them.

## Breaking changes

None in v0.2.0. Every v0.1.2 name and behaviour is kept. Fixes: `parse_linux_cpu_stat` no longer reads past the end of a short `cpu` line, and `parse_linux_meminfo` now estimates `available_memory` when `MemAvailable` is missing (it was 0). `SystemSnapshot` gained fields (swap, free memory, more CPU ticks, uptime, boot time, CPU count); `merge_snapshots` copies them. `parse_windows_key_values` is legacy: prefer `system_windows`.

Licensed under [MIT](LICENSE-MIT) or [Apache-2.0](LICENSE-APACHE).
