[CmdletBinding()]
param(
    # The tray icon and resident behaviour need a resident copy. Without this switch the test copy
    # runs with --no-resident and deliberately has no notification area icon.
    [switch]$Resident
)

$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$docsRoot = Split-Path -Parent $scriptDir
$root = Split-Path -Parent $docsRoot
Set-Location -LiteralPath $root

function Get-ArkeAtPath {
    param([string]$Path)
    return @(
        Get-Process -Name arke -ErrorAction SilentlyContinue | Where-Object {
            try {
                $_.Path -and ($_.Path -ieq $Path)
            } catch {
                $false
            }
        }
    )
}

function Wait-ArkeExit {
    param(
        [string]$Path,
        [int]$Seconds = 30
    )
    $deadline = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $deadline) {
        if ((Get-ArkeAtPath $Path).Count -eq 0) {
            return $true
        }
        Start-Sleep -Milliseconds 250
    }
    return ((Get-ArkeAtPath $Path).Count -eq 0)
}

$exitCode = 0
$restartInstalled = $false
$installed = Join-Path $env:LOCALAPPDATA 'Programs\Arke\arke.exe'
$fastExe = Join-Path $root 'target\release-fast\arke.exe'

try {
    Write-Host '===== Arke 日常快速测试 =====' -ForegroundColor Cyan
    Write-Host '日常入口会先构建快速版，再关闭安装版 Arke，随后启动快速版。'
    Write-Host '默认使用 --no-resident（不创建托盘图标）；验证托盘时请使用：测试入口.cmd -Resident'

    $toolchain = Join-Path $env:USERPROFILE '.rustup\toolchains\1.100.0-x86_64-pc-windows-msvc'
    $cargo = Join-Path $toolchain 'bin\cargo.exe'
    $rustc = Join-Path $toolchain 'bin\rustc.exe'
    $rustdoc = Join-Path $toolchain 'bin\rustdoc.exe'
    if (-not (Test-Path -LiteralPath $cargo -PathType Leaf)) {
        throw ("找不到 Rust 工具链 cargo.exe：" + $cargo)
    }
    if (-not (Test-Path -LiteralPath $rustc -PathType Leaf)) {
        throw ("找不到 rustc.exe：" + $rustc)
    }
    if (-not (Test-Path -LiteralPath $rustdoc -PathType Leaf)) {
        throw ("找不到 rustdoc.exe：" + $rustdoc)
    }

    $env:Path = (Join-Path $toolchain 'bin') + ';' + $env:Path
    $env:RUSTC = $rustc
    $env:RUSTDOC = $rustdoc
    $env:CARGO_SOURCE_CRATES_IO_REPLACE_WITH = 'rsproxy'
    $env:CARGO_SOURCE_RSPROXY_REGISTRY = 'sparse+https://rsproxy.cn/index/'
    $env:CARGO_HTTP_MULTIPLEXING = 'false'
    $env:CARGO_TERM_COLOR = 'never'

    $fastRunning = @(Get-ArkeAtPath $fastExe)
    if ($fastRunning.Count -gt 0) {
        throw '快速测试版仍在运行，请先关闭它的窗口后再执行测试入口'
    }

    Write-Host ''
    Write-Host '构建快速测试版（release-fast）...' -ForegroundColor Cyan
    $oldPreference = $ErrorActionPreference
    $buildCode = 1
    try {
        $ErrorActionPreference = 'Continue'
        & $cargo build --profile release-fast -p arke-app --bin arke 2>&1 |
            ForEach-Object { Write-Host $_ }
        $buildCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $oldPreference
    }
    if ($buildCode -ne 0) {
        throw ("快速构建失败（退出码 {0}）" -f $buildCode)
    }
    if (-not (Test-Path -LiteralPath $fastExe -PathType Leaf)) {
        throw ("找不到快速构建产物：" + $fastExe)
    }

    if (Test-Path -LiteralPath $installed -PathType Leaf) {
        $installedRunning = @(Get-ArkeAtPath $installed)
        if ($installedRunning.Count -gt 0) {
            Write-Host ''
            Write-Host '关闭正在运行的安装版 Arke，等待它完成退出...' -ForegroundColor Cyan
            Start-Process -FilePath $installed -ArgumentList '--quit' -WindowStyle Hidden -Wait | Out-Null
            if (-not (Wait-ArkeExit $installed 30)) {
                throw '安装版 Arke 未能在30秒内退出；为避免文件操作冲突，未启动快速测试版'
            }
            $restartInstalled = $true
        }
    }

    Write-Host ''
    if ($Resident) {
        Write-Host '启动快速测试版（驻留模式）。请从托盘菜单退出 Arke 结束本次测试。' -ForegroundColor Cyan
    } else {
        Write-Host '启动快速测试版（--no-resident，不驻留、无托盘图标）。关闭测试窗口后本次测试结束。' -ForegroundColor Cyan
    }
    $oldPreference = $ErrorActionPreference
    $runCode = 0
    try {
        $ErrorActionPreference = 'Continue'
        # Start-Process -Wait is required here: PowerShell can return from a GUI executable launch
        # before its window closes, which would restart the installed copy while the test copy is
        # still running and leave the old installed tray icon showing.
        if ($Resident) {
            $fast = Start-Process -FilePath $fastExe -PassThru -Wait
        } else {
            $fast = Start-Process -FilePath $fastExe -ArgumentList '--no-resident' -PassThru -Wait
        }
        $runCode = $fast.ExitCode
    } finally {
        $ErrorActionPreference = $oldPreference
    }
    if ($runCode -ne 0) {
        throw ("快速测试版退出码 {0}" -f $runCode)
    }
} catch {
    Write-Host ''
    Write-Host ("测试入口失败：" + $_.Exception.Message) -ForegroundColor Red
    $exitCode = 1
} finally {
    if ($restartInstalled -and (Test-Path -LiteralPath $installed -PathType Leaf)) {
        Write-Host ''
        Write-Host '快速测试结束，重新启动安装版 Arke...' -ForegroundColor Cyan
        try {
            Start-Process -FilePath $installed | Out-Null
        } catch {
            Write-Host ("重新启动安装版 Arke 失败：" + $_.Exception.Message) -ForegroundColor Red
            $exitCode = 1
        }
    }
}

exit $exitCode
