# Module map

## Capabilities

Install `tigr-system` with `daomai install tigr-system` and import `system`. There are no external module dependencies. Release verification covers Windows x64 and Linux x64.

| Task | Public API | Source |
| --- | --- | --- |
| Read Linux host memory, load averages, task counts and CPU ticks | `parse_linux_meminfo`, `parse_linux_loadavg`, `parse_linux_cpu_stat` | `system.tg` |
| Read a captured Windows host memory and load snapshot | `parse_windows_key_values` | `system.tg` |
| Estimate available macOS memory from page counts and read total memory | `parse_macos_vm_stat`, `parse_macos_sysctl` | `system.tg` |
| Combine memory, load and CPU fields into one report | `SystemSnapshot`, `merge_snapshots` | `system.tg` |

Pass captured text from the application. Supply the actual page size for `vm_stat` inputs. Zero may indicate missing data or a true zero. macOS parsing is tested using fixture text.

See the [consumer example](README.md#install-and-example).

Public API and dependency map for **tigr-system**, checked against `system.tg`.

- Distribution/import identifiers: `system`

## Source ownership

- `system.tg`

## Public API

- `system.tg` — `SystemSnapshot()`
- `system.tg` — `merge_snapshots(memory: SystemSnapshot, load: SystemSnapshot, cpu: SystemSnapshot)`
- `system.tg` — `parse_linux_cpu_stat(source: str)`
- `system.tg` — `parse_linux_loadavg(source: str)`
- `system.tg` — `parse_linux_meminfo(source: str)`
- `system.tg` — `parse_macos_sysctl(source: str)`
- `system.tg` — `parse_macos_vm_stat(source: str, page_size: int)`
- `system.tg` — `parse_windows_key_values(source: str)`

## Dependencies

- No import edges found.
