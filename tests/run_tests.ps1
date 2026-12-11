# Run from a clean checkout:  powershell -NoProfile -ExecutionPolicy Bypass -File tests\run_tests.ps1 [-Daomai path] [-NoWsl]
# Pure fixture tests on Windows and as a linux-x64 build in WSL; adapter smoke tests on each, compared with ground truth
# taken from the system itself (hostname, nproc, uname, /etc/machine-id, registry, CIM).
param([string]$Daomai = 'e:\github\Tigr\work\release\v0.2.4\payload\daomai.exe', [switch]$NoWsl, [string]$Distro = 'Debian')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $PSScriptRoot 'out'; New-Item -ItemType Directory -Force $out | Out-Null
$fail = 0; $total = 0
function Check([string]$name, [bool]$ok) { $script:total++; if (-not $ok) { $script:fail++; Write-Host "FAIL $name" } }
function Parse-Pairs($lines) { $h = @{}; foreach ($l in $lines) { $i = "$l".IndexOf('='); if ($i -gt 0) { $h[$l.Substring(0, $i)] = $l.Substring($i + 1) } }; $h }
function Build([string]$src, [string]$exe, [string[]]$extra = @()) {
    & $Daomai build (Join-Path $PSScriptRoot $src) -o $exe --path $root @extra | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "build failed: $src" }
}

# ---- Windows: pure tests, adapter smoke
$r = & $Daomai run --strict --path $root (Join-Path $PSScriptRoot 'test_parsers.tg'); $r | Out-Host; Check 'windows pure parsers' ($LASTEXITCODE -eq 0)
$r = & $Daomai run --strict --path $root (Join-Path $PSScriptRoot 'system_probe.tg'); Check 'windows legacy probe' ($LASTEXITCODE -eq 0)
Build 'smoke_windows.tg' (Join-Path $out 'smoke_windows.exe')
$w = Parse-Pairs (& (Join-Path $out 'smoke_windows.exe'))
$cs = Get-CimInstance Win32_ComputerSystem; $os = Get-CimInstance Win32_OperatingSystem
Check 'win hostname' ($w.hostname -ieq [System.Net.Dns]::GetHostName() -or $w.hostname -ieq $env:COMPUTERNAME)
Check 'win cpu_count' ([int]$w.cpu_count -eq [int]$cs.NumberOfLogicalProcessors)
Check 'win parallelism' ([int]$w.parallelism -ge 1 -and [int]$w.parallelism -le [int]$w.cpu_count)
Check 'win total memory' ([int64]$w.total_memory -eq [int64]$cs.TotalPhysicalMemory)
Check 'win available memory' ([int64]$w.available_memory -gt 0 -and [int64]$w.available_memory -le [int64]$w.total_memory)
Check 'win os_version' ($w.os_version -eq $os.Version)
Check 'win os_name' ($w.os_name -like 'Windows*')
Check 'win machine id' ($w.machine_id -eq (Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Cryptography').MachineGuid.ToLower())
Check 'win arch' ($w.arch -eq $(if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'aarch64' } else { 'x86_64' }))
$nowUnix = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
$bootRef = [DateTimeOffset]::new($os.LastBootUpTime).ToUnixTimeSeconds()
Check 'win boot time' ([math]::Abs([int64]$w.boot - $bootRef) -le 5)
Check 'win uptime' ([math]::Abs(($nowUnix - [int64]$w.boot) * 1000 - [int64]$w.uptime_ms) -le 5000)
Check 'win cpu ticks' ([int64]$w.idle_ticks -gt 0)

# ---- Linux (WSL): build with --target linux-x64
if (-not $NoWsl) {
    Build 'test_parsers.tg' (Join-Path $out 'test_parsers.elf') @('--target', 'linux-x64')
    Build 'smoke_linux.tg' (Join-Path $out 'smoke_linux.elf') @('--target', 'linux-x64')
    $wsl = (& wsl.exe -d $Distro -- wslpath -a ($out -replace '\\', '/')).Trim()
    $pure = & wsl.exe -d $Distro -- "$wsl/test_parsers.elf"; $pure | Out-Host; Check 'linux pure parsers' ($LASTEXITCODE -eq 0)
    $l = Parse-Pairs (& wsl.exe -d $Distro -- "$wsl/smoke_linux.elf")
    $truth = @'
. /etc/os-release
echo "hostname=$(hostname)"
echo "nproc_all=$(nproc --all)"
echo "nproc=$(nproc)"
echo "kernel=$(uname -r)"
echo "arch=$(uname -m)"
echo "machine_id=$(cat /etc/machine-id)"
echo "os_name=$PRETTY_NAME"
echo "os_version=$VERSION_ID"
echo "memtotal_kb=$(awk '/^MemTotal/{print $2}' /proc/meminfo)"
echo "uptime_s=$(cut -d' ' -f1 /proc/uptime)"
echo "btime=$(awk '/^btime/{print $2}' /proc/stat)"
'@
    [IO.File]::WriteAllText((Join-Path $out 'truth.sh'), ($truth -replace "`r", ''), (New-Object Text.UTF8Encoding $false))
    $t = Parse-Pairs (& wsl.exe -d $Distro -- sh "$wsl/truth.sh")
    Check 'linux hostname' ($l.hostname -eq $t.hostname)
    Check 'linux cpu_count' ([int]$l.cpu_count -eq [int]$t.nproc_all)
    Check 'linux parallelism' ([int]$l.parallelism -eq [int]$t.nproc)
    Check 'linux kernel' ($l.kernel -eq $t.kernel)
    Check 'linux arch' ($l.arch -eq $t.arch)
    Check 'linux machine id' ($l.machine_id -eq $t.machine_id)
    Check 'linux os name' ($l.os_name -eq $t.os_name)
    Check 'linux os version' ($l.os_version -eq $t.os_version)
    Check 'linux total memory' ([int64]$l.total_memory -eq 1024 * [int64]$t.memtotal_kb)
    Check 'linux available memory' ([int64]$l.available_memory -gt 0 -and [int64]$l.available_memory -le [int64]$l.total_memory)
    Check 'linux uptime' ([math]::Abs([double]$t.uptime_s * 1000 - [int64]$l.uptime_ms) -le 5000)
    Check 'linux boot' ([math]::Abs([int64]$t.btime - [int64]$l.boot) -le 5)
    Check 'linux stat cpus' ([int]$l.stat_cpus -ge 1 -and [int]$l.stat_cpus -le [int]$l.cpu_count)
}
Write-Host "tigr-system tests: $total adapter checks, $fail failures (parser counts are printed above)"
exit $(if ($fail -eq 0) { 0 } else { 1 })
