[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$dist = Join-Path $repositoryRoot 'dist'
$outputRoot = [IO.Path]::GetFullPath($OutputDirectory)
if ($PSVersionTable.PSEdition -cne 'Desktop' -or $PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1) {
    throw 'Release packaging requires Windows PowerShell 5.1.'
}
$manifest = Get-Content -LiteralPath (Join-Path $dist 'release-manifest.json') -Raw | ConvertFrom-Json
$version = [string]$manifest.version
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Release manifest version is invalid.' }

[void][IO.Directory]::CreateDirectory($outputRoot)
$packageName = 'WiFi-5GHz-Optimizer-v' + $version
$packageDirectory = Join-Path $outputRoot $packageName
$zipPath = Join-Path $outputRoot ($packageName + '.zip')
$notesPath = Join-Path $outputRoot 'RELEASE_NOTES.md'
$assetChecksumsPath = Join-Path $outputRoot 'RELEASE-ASSETS-SHA256.txt'
foreach ($path in @($packageDirectory, $zipPath, $notesPath, $assetChecksumsPath)) {
    if (Test-Path -LiteralPath $path) { throw ('Release output already exists: ' + $path) }
}
[void][IO.Directory]::CreateDirectory($packageDirectory)

foreach ($name in @('WiFi_5GHz_OneClick_Optimizer.bat', 'WiFi_5GHz_Emergency_Restore.bat', 'SHA256SUMS.txt', 'release-manifest.json')) {
    Copy-Item -LiteralPath (Join-Path $dist $name) -Destination (Join-Path $packageDirectory $name)
}
foreach ($name in @('README.md', 'README.en.md', 'LICENSE')) {
    Copy-Item -LiteralPath (Join-Path $repositoryRoot $name) -Destination (Join-Path $packageDirectory $name)
}

$startHere = @"
WiFi 5GHz Optimizer v$version

1. Keep both BAT files in this folder.
2. Connect the target WiFi and temporarily disconnect Ethernet/VPN.
3. Double-click WiFi_5GHz_OneClick_Optimizer.bat and approve UAC.
4. Use WiFi_5GHz_Emergency_Restore.bat only when you want to restore the last successful change.

简体中文：
1. 两个 BAT 文件必须保留在同一文件夹。
2. 连接目标 WiFi，并暂时断开有线网络和 VPN。
3. 双击 WiFi_5GHz_OneClick_Optimizer.bat，在管理员提示中点击“是”。
4. 如需撤销最近一次成功修改，再运行 WiFi_5GHz_Emergency_Restore.bat。

5GHz is a driver preference, not a guaranteed lock or speed promise. Read README.md before use.
5GHz 是驱动连接偏好，不是锁频或跑满千兆的保证。使用前请阅读项目 README。
"@
[IO.File]::WriteAllText((Join-Path $packageDirectory 'README-START-HERE.txt'), $startHere, (New-Object Text.UTF8Encoding($true)))

Add-Type -AssemblyName System.IO.Compression -ErrorAction Stop
Add-Type -AssemblyName System.IO.Compression.FileSystem -ErrorAction Stop
$orderedPackageNames = @(
    'LICENSE',
    'README-START-HERE.txt',
    'README.en.md',
    'README.md',
    'SHA256SUMS.txt',
    'WiFi_5GHz_Emergency_Restore.bat',
    'WiFi_5GHz_OneClick_Optimizer.bat',
    'release-manifest.json'
)
$actualPackageFiles = @(Get-ChildItem -LiteralPath $packageDirectory -File)
if ($actualPackageFiles.Count -ne $orderedPackageNames.Count) { throw 'Package directory does not contain the exact release allowlist.' }
foreach ($file in $actualPackageFiles) {
    if ($orderedPackageNames -cnotcontains $file.Name) { throw ('Unexpected package file: ' + $file.Name) }
}
$packageFiles = @($orderedPackageNames | ForEach-Object {
    $path = Join-Path $packageDirectory $_
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw ('Required package file is missing: ' + $_) }
    Get-Item -LiteralPath $path
})
$zipStream = New-Object IO.FileStream($zipPath, [IO.FileMode]::CreateNew, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
$writeArchive = New-Object IO.Compression.ZipArchive($zipStream, [IO.Compression.ZipArchiveMode]::Create, $false)
try {
    $fixedTimestamp = New-Object DateTimeOffset(2000, 1, 1, 0, 0, 0, [TimeSpan]::Zero)
    foreach ($file in $packageFiles) {
        $entry = $writeArchive.CreateEntry(($packageName + '/' + $file.Name), [IO.Compression.CompressionLevel]::Optimal)
        $entry.LastWriteTime = $fixedTimestamp
        $sourceStream = [IO.File]::OpenRead($file.FullName)
        $entryStream = $entry.Open()
        try {
            $sourceStream.CopyTo($entryStream)
        }
        finally {
            $entryStream.Dispose()
            $sourceStream.Dispose()
        }
    }
}
finally {
    $writeArchive.Dispose()
    $zipStream.Dispose()
}

$archive = [IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    $expectedPackageFiles = $packageFiles
    $fileEntries = @($archive.Entries | Where-Object { -not [string]::IsNullOrEmpty($_.Name) })
    if ($fileEntries.Count -ne $expectedPackageFiles.Count) { throw 'ZIP entry count does not match the package directory.' }
    foreach ($file in $expectedPackageFiles) {
        $expectedEntryName = $packageName + '/' + $file.Name
        $matches = @($fileEntries | Where-Object { $_.FullName -ceq $expectedEntryName })
        if ($matches.Count -ne 1) { throw ('ZIP entry is missing, duplicated or misplaced: ' + $file.Name) }
        $entry = $matches[0]
        if ([long]$entry.Length -ne [long]$file.Length) { throw ('ZIP entry length mismatch: ' + $file.Name) }
        $stream = $entry.Open()
        $sha = [Security.Cryptography.SHA256]::Create()
        try {
            $entryHash = ([BitConverter]::ToString($sha.ComputeHash($stream))).Replace('-', '')
        }
        finally {
            $sha.Dispose()
            $stream.Dispose()
        }
        $sourceHash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($entryHash -cne $sourceHash) { throw ('ZIP entry byte mismatch: ' + $file.Name) }
    }
}
finally {
    $archive.Dispose()
}

foreach ($entry in $manifest.files) {
    $artifactPath = Join-Path $dist ([string]$entry.name)
    if (-not (Test-Path -LiteralPath $artifactPath -PathType Leaf)) { throw ('Manifest artifact is missing: ' + [string]$entry.name) }
    $artifact = Get-Item -LiteralPath $artifactPath
    $artifactHash = (Get-FileHash -LiteralPath $artifactPath -Algorithm SHA256).Hash.ToUpperInvariant()
    if ($artifact.Length -ne [long]$entry.bytes -or $artifactHash -cne ([string]$entry.sha256).ToUpperInvariant()) { throw ('Manifest artifact mismatch: ' + [string]$entry.name) }
}

$checksumInputs = @(
    (Join-Path $dist 'WiFi_5GHz_OneClick_Optimizer.bat'),
    (Join-Path $dist 'WiFi_5GHz_Emergency_Restore.bat'),
    (Join-Path $dist 'SHA256SUMS.txt'),
    (Join-Path $dist 'release-manifest.json'),
    $zipPath
)
$assetChecksumLines = foreach ($path in $checksumInputs) {
    $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToUpperInvariant()
    $hash + '  ' + [IO.Path]::GetFileName($path)
}
[IO.File]::WriteAllText($assetChecksumsPath, (($assetChecksumLines -join "`n") + "`n"), (New-Object Text.UTF8Encoding($false)))

$main = @($manifest.files | Where-Object { $_.name -eq 'WiFi_5GHz_OneClick_Optimizer.bat' })
$restore = @($manifest.files | Where-Object { $_.name -eq 'WiFi_5GHz_Emergency_Restore.bat' })
if ($main.Count -ne 1 -or $restore.Count -ne 1) { throw 'Release manifest must contain exactly one optimizer and one restore artifact.' }
$mainHash = ([string]$main[0].sha256).ToUpperInvariant()
$restoreHash = ([string]$restore[0].sha256).ToUpperInvariant()
$zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToUpperInvariant()
$notes = @(
    ('## WiFi 5GHz Optimizer v' + $version),
    '',
    'This release contains the paired optimizer and emergency restore scripts. Keep their original names and place them in the same directory.',
    '',
    '### SHA-256',
    '',
    ('- `WiFi_5GHz_OneClick_Optimizer.bat`: `' + $mainHash + '`'),
    ('- `WiFi_5GHz_Emergency_Restore.bat`: `' + $restoreHash + '`'),
    '',
    '### Safety model',
    '',
    '- Targets only the currently connected physical WiFi adapter after GUID, PnP ID, driver version and SSID checks.',
    '- Writes only uniquely recognized, reversible settings and verifies them after the adapter reconnects.',
    '- Persists a transaction record before each attempted device change and uses compare-and-swap rollback.',
    '- Skips unknown OEM enum mappings and skips the power setting on Modern Standby systems.',
    '- CI executes offline parsers, mocks and integrity fixtures only; it never runs the release BAT files or changes a network adapter.',
    '',
    '### Important limitations',
    '',
    'Preferred 5GHz is a driver preference, not a forced band lock. It does not guarantee that an access point offers 5GHz or that a gigabit connection reaches line rate. A short Cloudflare download test is attempted only when Windows reports an unrestricted connection; the combined before/after samples are capped at approximately 64 MiB.',
    '',
    ('The ZIP SHA-256 is `' + $zipHash + '`. Verify all downloadable payload assets with `RELEASE-ASSETS-SHA256.txt`.'),
    '',
    'See `README.md`, `SECURITY.md` and `CHANGELOG.md` in the repository before use.'
) -join "`n"
[IO.File]::WriteAllText($notesPath, $notes, (New-Object Text.UTF8Encoding($false)))

[pscustomobject]@{ Version = $version; ZipPath = $zipPath; NotesPath = $notesPath; AssetChecksumsPath = $assetChecksumsPath }
