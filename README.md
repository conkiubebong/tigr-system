# tigr-system

Host information for Tigr on Windows and Linux: hostname, CPU count and usage, RAM, swap, uptime, load averages, OS version, machine ID, and architecture. Pure parsers plus OS adapters.

## Install

```
daomai install tigr-system
```

## Quick start

```tigr
from system_windows import host_info  # or system_linux

info = host_info()
print(info.hostname)
print(info.os_name, info.os_version)
print(info.cpu_count, "CPUs")
print(info.total_memory, "bytes RAM")
print(info.uptime_ms, "ms uptime")
```

## API

### `HostInfo`
Everything an adapter's `host_info()` reports. Fields: `hostname`, `os_name`, `os_version`, `kernel_version`, `arch`, `machine_id`, `cpu_count`, `available_parallelism`, `total_memory`, `available_memory`, `free_memory`, `swap_total`, `swap_free`, `uptime_ms`, `boot_unix_seconds`, `load1_milli`, `load5_milli`, `load15_milli`.

### `SystemSnapshot`
Portable host counters. Fields: `total_memory`, `available_memory`, `cpu_user_ticks`, `cpu_system_ticks`, `cpu_idle_ticks`, `cpu_count`, `load1_milli`, `load5_milli`, `load15_milli`, `process_count`, `uptime_ms`, `boot_unix_seconds`.

### `OsRelease`
Parsed `/etc/os-release` fields: `id`, `name`, `pretty_name`, `version`, `version_id`.

### `parse_linux_meminfo(source: str) -> SystemSnapshot`
Parse `/proc/meminfo` text without opening the file.

### `parse_linux_loadavg(source: str) -> SystemSnapshot`
Parse `/proc/loadavg` into thousandths.

### `parse_linux_cpu_stat(source: str) -> SystemSnapshot`
Parse the aggregate `cpu` line from `/proc/stat`.

### `parse_linux_uptime(source: str) -> SystemSnapshot`
Parse `/proc/uptime` into milliseconds.

### `parse_os_release(source: str) -> OsRelease`
Parse `/etc/os-release` key/value text.

### `parse_machine_id(source: str) -> str`
Validate and return a `/etc/machine-id` value (32 hex digits), or `""`.

### `normalize_guid(source: str) -> str`
Lower-case a Windows `MachineGuid` GUID and drop braces; `""` if invalid.

### `normalize_arch(name: str) -> str`
Map architecture names (uname, Windows, Go/Rust) to a canonical set: `x86_64`, `aarch64`, `arm`, etc.

### `windows_name(major: int, minor: int, build: int, workstation: bool) -> str`
Marketing name of a Windows version from `RtlGetVersion` numbers (build 22000+ is Windows 11).

### `merge_snapshots(memory: SystemSnapshot, load: SystemSnapshot, cpu: SystemSnapshot) -> SystemSnapshot`
Combine independent memory, load and CPU snapshots.

### `limit_parallelism(affinity: int, cgroup_limit: int) -> int`
Return `available_parallelism`: affinity count lowered to any cgroup CPU limit, at least 1.

## Platform support

| Platform | Status |
|----------|--------|
| Windows x64 | ✅ |
| Linux x64 | ✅ |
| Android ARM64 | ❌ |

## License
MIT or Apache-2.0 — see LICENSE files.
