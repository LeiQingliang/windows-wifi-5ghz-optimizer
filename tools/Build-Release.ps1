[CmdletBinding()]
param(
    [string]$SourceDirectory,
    [string]$OutputDirectory,
    [string]$Version = '4.1.1'
)

$ErrorActionPreference = 'Stop'
$scriptDirectory = [IO.Path]::GetFullPath($PSScriptRoot)
if ([string]::IsNullOrWhiteSpace($SourceDirectory)) { $SourceDirectory = Join-Path $scriptDirectory '..\src' }
if ([string]::IsNullOrWhiteSpace($OutputDirectory)) { $OutputDirectory = Join-Path $scriptDirectory '..\dist' }
$utf8Strict = New-Object Text.UTF8Encoding($false, $true)
$utf8NoBom = New-Object Text.UTF8Encoding($false)
$sourceRoot = [IO.Path]::GetFullPath($SourceDirectory)
$outputRoot = [IO.Path]::GetFullPath($OutputDirectory)

function Read-Source([string]$Name) {
    $path = [IO.Path]::GetFullPath((Join-Path $sourceRoot $Name))
    if (-not $path.StartsWith($sourceRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw 'Source path escaped the source directory.'
    }
    return [regex]::Replace([IO.File]::ReadAllText($path, $utf8Strict), '\r?\n', "`n")
}

function Convert-ToCrlf([string]$Text) {
    return [regex]::Replace($Text, '\r?\n', "`r`n")
}

function Get-Sha256([string]$Path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        return [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($Path))).Replace('-', '')
    }
    finally {
        $sha.Dispose()
    }
}

$runner = Read-Source 'elevated-runner.ps1'
$payload = Read-Source 'optimizer-payload.ps1'
$mainTemplate = Read-Source 'main-bootstrap.bat.in'
$restoreTemplate = Read-Source 'emergency-restore.bat.in'
$runnerBase64 = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($runner))

if ([regex]::Matches($mainTemplate, [regex]::Escape('@@RUNNER_TEMPLATE_B64@@')).Count -ne 1) { throw 'Main runner placeholder count is invalid.' }
if ([regex]::Matches($restoreTemplate, [regex]::Escape('@@RUNNER_TEMPLATE_B64@@')).Count -ne 1) { throw 'Restore runner placeholder count is invalid.' }
if ([regex]::Matches($restoreTemplate, [regex]::Escape('@@MAIN_SHA256@@')).Count -ne 1) { throw 'Restore hash placeholder count is invalid.' }

[void][IO.Directory]::CreateDirectory($outputRoot)
$mainName = 'WiFi_5GHz_OneClick_Optimizer.bat'
$restoreName = 'WiFi_5GHz_Emergency_Restore.bat'
$mainPath = Join-Path $outputRoot $mainName
$restorePath = Join-Path $outputRoot $restoreName

$mainText = $mainTemplate.Replace('@@RUNNER_TEMPLATE_B64@@', $runnerBase64) + ':__WIFI5G_SAFE_PS_6D4C2A91__' + "`n" + $payload
[IO.File]::WriteAllText($mainPath, (Convert-ToCrlf $mainText), $utf8NoBom)
$mainHash = Get-Sha256 $mainPath

$restoreText = $restoreTemplate.Replace('@@RUNNER_TEMPLATE_B64@@', $runnerBase64).Replace('@@MAIN_SHA256@@', $mainHash)
[IO.File]::WriteAllText($restorePath, (Convert-ToCrlf $restoreText), $utf8NoBom)
$restoreHash = Get-Sha256 $restorePath

$mainBytes = (Get-Item -LiteralPath $mainPath).Length
$restoreBytes = (Get-Item -LiteralPath $restorePath).Length
$manifest = @"
{
  "schema": 1,
  "version": "$Version",
  "files": [
    {
      "name": "$mainName",
      "sha256": "$mainHash",
      "bytes": $mainBytes
    },
    {
      "name": "$restoreName",
      "sha256": "$restoreHash",
      "bytes": $restoreBytes,
      "requiresMainSha256": "$mainHash"
    }
  ]
}
"@
[IO.File]::WriteAllText((Join-Path $outputRoot 'release-manifest.json'), ([regex]::Replace($manifest, '\r?\n', "`n") + "`n"), $utf8NoBom)
$sums = $mainHash + ' *' + $mainName + "`n" + $restoreHash + ' *' + $restoreName + "`n"
[IO.File]::WriteAllText((Join-Path $outputRoot 'SHA256SUMS.txt'), $sums, $utf8NoBom)

[pscustomobject]@{
    Version = $Version
    MainSha256 = $mainHash
    RestoreSha256 = $restoreHash
    OutputDirectory = $outputRoot
}
