[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

$temporaryBase = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$temporaryRoot = [IO.Path]::Combine($temporaryBase, ('WiFi5GReleasePackageQA-' + [guid]::NewGuid().ToString('N')))
[void][IO.Directory]::CreateDirectory($temporaryRoot)
try {
    $firstRoot = Join-Path $temporaryRoot 'first'
    $secondRoot = Join-Path $temporaryRoot 'second'
    [void][IO.Directory]::CreateDirectory($firstRoot)
    [void][IO.Directory]::CreateDirectory($secondRoot)
    $result = & (Join-Path $PSScriptRoot 'New-ReleasePackage.ps1') -OutputDirectory $firstRoot
    $second = & (Join-Path $PSScriptRoot 'New-ReleasePackage.ps1') -OutputDirectory $secondRoot
    Assert-True ([string]$result.Version -ceq '4.1.1') 'Package version is incorrect.'
    Assert-True ([string]$second.Version -ceq [string]$result.Version) 'Repeated package version is inconsistent.'
    foreach ($path in @([string]$result.ZipPath, [string]$result.NotesPath, [string]$result.AssetChecksumsPath)) {
        Assert-True (Test-Path -LiteralPath $path -PathType Leaf) ('Package output is missing: ' + $path)
    }

    $checksumMap = @{}
    foreach ($line in [IO.File]::ReadAllLines([string]$result.AssetChecksumsPath)) {
        Assert-True ($line -match '^([0-9A-F]{64})  ([^\\/]+)$') ('Invalid release-asset checksum line: ' + $line)
        Assert-True (-not $checksumMap.ContainsKey($matches[2])) ('Duplicate release-asset checksum: ' + $matches[2])
        $checksumMap[$matches[2]] = $matches[1]
    }
    $expectedPaths = @(
        (Join-Path $repositoryRoot 'dist\WiFi_5GHz_OneClick_Optimizer.bat'),
        (Join-Path $repositoryRoot 'dist\WiFi_5GHz_Emergency_Restore.bat'),
        (Join-Path $repositoryRoot 'dist\SHA256SUMS.txt'),
        (Join-Path $repositoryRoot 'dist\release-manifest.json'),
        ([string]$result.ZipPath)
    )
    Assert-True ($checksumMap.Count -eq $expectedPaths.Count) 'Release-asset checksum count is incorrect.'
    foreach ($path in $expectedPaths) {
        $name = [IO.Path]::GetFileName($path)
        Assert-True ($checksumMap.ContainsKey($name)) ('Release-asset checksum is missing: ' + $name)
        Assert-True ((Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ceq $checksumMap[$name]) ('Release-asset checksum mismatch: ' + $name)
    }
    $zipHash = (Get-FileHash -LiteralPath ([string]$result.ZipPath) -Algorithm SHA256).Hash
    Assert-True ($zipHash -ceq (Get-FileHash -LiteralPath ([string]$second.ZipPath) -Algorithm SHA256).Hash) 'Versioned ZIP is not byte-reproducible.'

    $manifest = Get-Content -LiteralPath (Join-Path $repositoryRoot 'dist\release-manifest.json') -Raw | ConvertFrom-Json
    $main = @($manifest.files | Where-Object { $_.name -eq 'WiFi_5GHz_OneClick_Optimizer.bat' })
    $restore = @($manifest.files | Where-Object { $_.name -eq 'WiFi_5GHz_Emergency_Restore.bat' })
    Assert-True ($main.Count -eq 1 -and $restore.Count -eq 1) 'Manifest artifact selection for release notes is ambiguous.'
    $notes = [IO.File]::ReadAllText([string]$result.NotesPath)
    $expectedMainLine = '- `WiFi_5GHz_OneClick_Optimizer.bat`: `' + ([string]$main[0].sha256).ToUpperInvariant() + '`'
    $expectedRestoreLine = '- `WiFi_5GHz_Emergency_Restore.bat`: `' + ([string]$restore[0].sha256).ToUpperInvariant() + '`'
    $expectedZipText = 'The ZIP SHA-256 is `' + $zipHash + '`.'
    Assert-True ($notes.Contains($expectedMainLine)) 'Release notes do not contain the resolved optimizer hash.'
    Assert-True ($notes.Contains($expectedRestoreLine)) 'Release notes do not contain the resolved restore hash.'
    Assert-True ($notes.Contains($expectedZipText)) 'Release notes do not contain the resolved ZIP hash.'
    Assert-True (-not $notes.Contains('$(')) 'Release notes contain an unexpanded PowerShell expression.'
    Assert-True ($notes.IndexOf($temporaryRoot, [StringComparison]::OrdinalIgnoreCase) -lt 0) 'Release notes disclose the temporary build path.'
    Assert-True ((Get-FileHash -LiteralPath ([string]$result.NotesPath) -Algorithm SHA256).Hash -ceq (Get-FileHash -LiteralPath ([string]$second.NotesPath) -Algorithm SHA256).Hash) 'Release notes are not byte-reproducible.'
}
finally {
    if (Test-Path -LiteralPath $temporaryRoot) {
        $resolved = [IO.Path]::GetFullPath($temporaryRoot)
        if ($resolved.StartsWith($temporaryBase, [StringComparison]::OrdinalIgnoreCase) -and [IO.Path]::GetFileName($resolved).StartsWith('WiFi5GReleasePackageQA-', [StringComparison]::Ordinal)) {
            [IO.Directory]::Delete($resolved, $true)
        }
    }
}

'RELEASE_PACKAGE_QA_OK'
