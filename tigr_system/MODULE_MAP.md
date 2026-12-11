# Module map

Public API and dependency map for **tigr-system**.

- Distribution `tigr-system`; imports `system`, `system_windows`, `system_linux`.
- No dependencies.

## Capabilities

| Capability | Public API | Source | Targets |
| --- | --- | --- | --- |
| Parse Linux, Windows (legacy) and macOS snapshots, cgroup limits, os-release, machine ids, architecture names | `parse_*`, `limit_parallelism`, `normalize_guid`, `normalize_arch`, `arch_from_windows`, `windows_name`, `merge_snapshots`, `SystemSnapshot`, `OsRelease`, `HostInfo` | `system.tg` | windows-x64, linux-x64 |
| Windows host information | `host_info`, `hostname`, `cpu_count`, `available_parallelism`, `memory`, `cpu_times`, `uptime_ms`, `boot_unix_seconds`, `os_name`, `os_version`, `kernel_version`, `os_product_name`, `windows_version`, `arch`, `machine_id`, `registry_string` | `system_windows.tg` | windows-x64 |
| Linux host information | `host_info`, `hostname`, `cpu_count`, `affinity_count`, `available_parallelism`, `memory`, `load_average`, `cpu_times`, `uptime_ms`, `boot_unix_seconds`, `os_release`, `os_name`, `os_version`, `kernel_name`, `kernel_release`, `kernel_version`, `arch`, `machine_id`, `read_text` | `system_linux.tg` | linux-x64 |

## Source ownership

| File | Owns |
| --- | --- |
| `system.tg` | all parsing and data classes; no externs |
| `system_windows.tg` | kernel32 `GetTickCount64`, `GetComputerNameExW`, `GlobalMemoryStatusEx`, `GetNativeSystemInfo`, `GetActiveProcessorCount`, `GetCurrentProcess`, `GetProcessAffinityMask`, `GetSystemTimeAsFileTime`, `GetSystemTimes`; ntdll `RtlGetVersion`; advapi32 `RegGetValueW` |
| `system_linux.tg` | libc `open64`, `close`, `read`, `calloc`, `free`, `gethostname`, `uname`, `sysconf`, `sched_getaffinity`, `sysinfo`, `time` |

## Dependencies

- `system_windows` and `system_linux` import `system`. Never import both adapters in one program.
