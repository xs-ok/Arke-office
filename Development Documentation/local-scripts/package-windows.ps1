[CmdletBinding()]
param(
    [string]$Tag = '',
    [switch]$PreflightOnly
)

$ErrorActionPreference = 'Stop'

$scriptDir = $PSScriptRoot
$docsRoot = Split-Path -Parent $scriptDir
$root = Split-Path -Parent $docsRoot
Set-Location -LiteralPath $root

$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$dist = Join-Path $root 'dist'
$logDir = Join-Path $dist 'logs'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$logPath = Join-Path $logDir "package-$stamp.log"
$transcriptStarted = $false
$setupStage = $null

function Write-Step {
    param([string]$Text)
    Write-Host ''
    Write-Host ("===== " + $Text + " =====") -ForegroundColor Cyan
}

function Invoke-External {
    param(
        [string]$FilePath,
        [string[]]$Arguments,
        [string]$Description
    )
    Write-Host ("> " + $FilePath + " " + ($Arguments -join ' '))
    $oldPreference = $ErrorActionPreference
    $exitCode = 1
    try {
        $ErrorActionPreference = 'Continue'
        & $FilePath @Arguments 2>&1 | ForEach-Object { Write-Host $_ }
        $exitCode = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $oldPreference
    }
    if ($exitCode -ne 0) {
        throw ("{0}失败（退出码 {1}）" -f $Description, $exitCode)
    }
}

function Find-Iscc {
    $candidates = @()
    if ($env:ISCC) {
        $candidates += $env:ISCC
        $command = Get-Command $env:ISCC -ErrorAction SilentlyContinue
        if ($command) { $candidates += $command.Source }
    }
    $candidates += @(
        (Join-Path $env:LOCALAPPDATA 'Programs\InnoSetup-6.7.4\ISCC.exe'),
        (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'),
        'C:\Program Files (x86)\Inno Setup 6\ISCC.exe',
        'C:\Program Files\Inno Setup 6\ISCC.exe'
    )
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Leaf)) {
            return (Resolve-Path -LiteralPath $candidate).Path
        }
    }
    return $null
}

$exitCode = 0
try {
    try { Stop-Transcript -ErrorAction SilentlyContinue | Out-Null } catch {}
    Start-Transcript -Path $logPath -Force | Out-Null
    $transcriptStarted = $true

    Write-Step 'Arke 完整打包'
    Write-Host ("仓库：" + $root)
    Write-Host ("开始时间：" + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))

    $cargoToml = Join-Path $root 'Cargo.toml'
    $cargoText = [System.IO.File]::ReadAllText($cargoToml, [System.Text.Encoding]::UTF8)
    $versionMatch = [regex]::Match(
        $cargoText,
        '(?ms)^\[workspace\.package\].*?^version\s*=\s*"([^"]+)"'
    )
    if (-not $versionMatch.Success) {
        throw 'Cargo.toml 中找不到 [workspace.package] version'
    }
    $version = $versionMatch.Groups[1].Value
    if ($version -notmatch '^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?$') {
        throw ("版本号格式不正确：" + $version)
    }

    $Tag = $Tag.Trim()
    $isRelease = [string]::IsNullOrWhiteSpace($Tag)
    if (-not $isRelease -and $Tag -notmatch '^[0-9A-Za-z][0-9A-Za-z._-]*$') {
        throw ("包标识只能包含字母、数字、点、下划线和连字符，且必须以字母或数字开头：" + $Tag)
    }

    if ($isRelease) {
        $baseName = "Arke-office-$version"
        $checksumName = "SHA256SUMS-$version.txt"
        $tagLabel = 'Arke-office（默认发布名）'
    } else {
        $baseName = "Arke-$version-$Tag"
        $checksumName = "SHA256SUMS-$version-$Tag.txt"
        $tagLabel = $Tag
    }
    $portableName = "$baseName-Portable.exe"
    $setupName = "$baseName-Setup.exe"
    Write-Host ("版本：" + $version)
    Write-Host ("包标识：" + $tagLabel)
    Write-Host ("便携版目标：" + (Join-Path $dist $portableName))
    Write-Host ("安装版目标：" + (Join-Path $dist $setupName))

    $git = Get-Command git.exe -ErrorAction SilentlyContinue
    if ($git) {
        $headFull = (& $git.Source -C $root rev-parse HEAD 2>$null | Select-Object -First 1)
        $headShort = (& $git.Source -C $root rev-parse --short HEAD 2>$null | Select-Object -First 1)
        $dirtyLines = @(& $git.Source -C $root -c core.quotepath=false status --short 2>$null)
        Write-Host ("当前 HEAD：" + $headFull)
        if ($dirtyLines.Count -gt 0) {
            Write-Host '当前工作区有未提交改动，本次会把这些改动一起编译进包：'
            foreach ($line in $dirtyLines) { Write-Host ("  " + $line) }
        } else {
            Write-Host '当前工作区干净。'
        }
    } else {
        Write-Host '未找到 git；跳过 HEAD 和工作区状态记录。'
    }

    Write-Step '预检环境'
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
    $cargoBin = Join-Path $env:USERPROFILE '.cargo\bin'
    $nextest = Join-Path $cargoBin 'cargo-nextest.exe'
    if (-not (Test-Path -LiteralPath $nextest -PathType Leaf)) {
        throw ("找不到 cargo-nextest.exe：" + $nextest + "。请用固定工具链执行 cargo install cargo-nextest --locked")
    }

    $iscc = Find-Iscc
    if (-not $iscc) {
        throw '找不到 Inno Setup 6 的 ISCC.exe，请安装 Inno Setup 6.7.4 或设置 ISCC 环境变量'
    }
    $iss = Join-Path $root 'installer\arke.iss'
    if (-not (Test-Path -LiteralPath $iss -PathType Leaf)) {
        throw ("找不到安装器脚本：" + $iss)
    }

    $compilerRoot = Split-Path -Parent $iscc
    $defaultIsl = Join-Path $compilerRoot 'Default.isl'
    if (-not (Test-Path -LiteralPath $defaultIsl -PathType Leaf)) {
        throw ("找不到 Inno Setup 默认语言文件：" + $defaultIsl)
    }
    $requiredLanguages = @(
        'ChineseTraditional.isl',
        'ChineseSimplified.isl',
        'Japanese.isl',
        'German.isl',
        'Spanish.isl',
        'BrazilianPortuguese.isl',
        'Russian.isl',
        'French.isl',
        'Korean.isl',
        'Thai.isl',
        'Vietnamese.isl',
        'Italian.isl',
        'Polish.isl',
        'Ukrainian.isl',
        'Slovak.isl',
        'Czech.isl'
    )
    foreach ($language in $requiredLanguages) {
        $languagePath = Join-Path (Join-Path $compilerRoot 'Languages') $language
        if (-not (Test-Path -LiteralPath $languagePath -PathType Leaf)) {
            throw ("缺少 Inno Setup 语言文件：" + $languagePath)
        }
    }
    Write-Host ("工具链：" + $toolchain)
    Write-Host ("Inno Setup：" + $iscc)
    Write-Host ("安装器脚本：" + $iss)

    $env:Path = (Join-Path $toolchain 'bin') + ';' + $cargoBin + ';' + $env:Path
    $env:RUSTC = $rustc
    $env:RUSTDOC = $rustdoc
    $env:CARGO_SOURCE_CRATES_IO_REPLACE_WITH = 'rsproxy'
    $env:CARGO_SOURCE_RSPROXY_REGISTRY = 'sparse+https://rsproxy.cn/index/'
    $env:CARGO_HTTP_MULTIPLEXING = 'false'
    $env:CARGO_TERM_COLOR = 'never'
    $env:ARKE_REQUIRE_ALL_LANGUAGES = '1'

    if ($PreflightOnly) {
        Write-Host ''
        Write-Host '预检通过；未执行完整测试、release构建或文件复制。' -ForegroundColor Green
    } else {
        Write-Step '[1/5] 完整测试（只做一次）'
        # 与项目 CI 一致：nextest 让每个测试在独立进程中运行，避免 UI 测试和全局状态互相干扰。
        Invoke-External $cargo @('nextest', 'run', '--locked', '--workspace', '--profile', 'ci') '完整测试'

        Write-Step '[2/5] 最终 release 构建'
        Invoke-External $cargo @('build', '--release', '-p', 'arke-app', '--bin', 'arke') 'release构建'
        $builtExe = Join-Path $root 'target\release\arke.exe'
        if (-not (Test-Path -LiteralPath $builtExe -PathType Leaf)) {
            throw ("找不到最终可执行文件：" + $builtExe)
        }

        Write-Step '[3/5] 编译安装包'
        $setupStage = Join-Path $dist ("setup-stage-" + $stamp)
        if (Test-Path -LiteralPath $setupStage) {
            Remove-Item -LiteralPath $setupStage -Recurse -Force
        }
        New-Item -ItemType Directory -Path $setupStage -Force | Out-Null
        $isccArgs = @(
            ("/DAppVersion=" + $version),
            '/DArch=x64',
            ("/DSourceExe=" + $builtExe),
            ("/O" + $setupStage),
            $iss
        )
        Invoke-External $iscc $isccArgs 'Inno Setup安装包编译'
        $compiledSetup = Join-Path $setupStage ("arke-" + $version + "-setup.exe")
        if (-not (Test-Path -LiteralPath $compiledSetup -PathType Leaf)) {
            throw ("找不到安装包产物：" + $compiledSetup)
        }

        Write-Step '[4/5] 生成便携版、安装版和校验值'
        New-Item -ItemType Directory -Path $dist -Force | Out-Null
        $portableOut = Join-Path $dist $portableName
        $setupOut = Join-Path $dist $setupName
        Copy-Item -LiteralPath $builtExe -Destination $portableOut -Force
        Copy-Item -LiteralPath $compiledSetup -Destination $setupOut -Force
        $portableHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $portableOut).Hash
        $setupHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $setupOut).Hash
        $checksumPath = Join-Path $dist $checksumName
        $checksumLines = @(
            ($portableHash + '  ' + $portableName),
            ($setupHash + '  ' + $setupName)
        )
        [System.IO.File]::WriteAllText(
            $checksumPath,
            (($checksumLines -join "`n") + "`n"),
            [System.Text.Encoding]::ASCII
        )

        Write-Step '[5/5] 备份并输出到桌面'
        $desktop = [Environment]::GetFolderPath('Desktop')
        if (-not $desktop -or -not (Test-Path -LiteralPath $desktop -PathType Container)) {
            throw '找不到当前用户的桌面目录'
        }
        $backupDir = Join-Path $dist ("previous\" + $stamp)
        foreach ($name in @($portableName, $setupName)) {
            $desktopPath = Join-Path $desktop $name
            if (Test-Path -LiteralPath $desktopPath -PathType Leaf) {
                New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
                Move-Item -LiteralPath $desktopPath -Destination (Join-Path $backupDir $name)
                Write-Host ("已把桌面旧包移到备份目录：" + $desktopPath)
            }
        }
        foreach ($name in @($portableName, $setupName)) {
            Copy-Item -LiteralPath (Join-Path $dist $name) -Destination (Join-Path $desktop $name) -Force
        }
        $portableDesktopHash = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $desktop $portableName)).Hash
        $setupDesktopHash = (Get-FileHash -Algorithm SHA256 -LiteralPath (Join-Path $desktop $setupName)).Hash
        if ($portableDesktopHash -ne $portableHash -or $setupDesktopHash -ne $setupHash) {
            throw '桌面输出文件哈希与构建目录中的文件不一致'
        }

        $portableItem = Get-Item -LiteralPath $portableOut
        $setupItem = Get-Item -LiteralPath $setupOut
        Write-Host ''
        Write-Host '打包完成。' -ForegroundColor Green
        Write-Host ("  便携版：" + $portableOut)
        Write-Host ("    大小=" + $portableItem.Length + " 字节  SHA-256=" + $portableHash)
        Write-Host ("  安装版：" + $setupOut)
        Write-Host ("    大小=" + $setupItem.Length + " 字节  SHA-256=" + $setupHash)
        Write-Host ("  校验文件：" + $checksumPath)
        if (Test-Path -LiteralPath $backupDir) {
            Write-Host ("  旧包备份：" + $backupDir)
        }
        Write-Host ("  桌面副本：" + $desktop)
        Write-Host ("  日志：" + $logPath)
        Write-Host '没有安装或替换当前安装目录，也没有启动Arke。'

        Remove-Item -LiteralPath $setupStage -Recurse -Force -ErrorAction SilentlyContinue
    }
} catch {
    Write-Host ''
    Write-Host ("打包失败：" + $_.Exception.Message) -ForegroundColor Red
    Write-Host ("日志：" + $logPath)
    $exitCode = 1
} finally {
    if ($transcriptStarted) {
        try { Stop-Transcript | Out-Null } catch {}
    }
}

exit $exitCode
