# Module map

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
