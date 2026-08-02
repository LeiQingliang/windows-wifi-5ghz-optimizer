param(
    [string]$BatPath = (Join-Path $PSScriptRoot '..\dist\WiFi_5GHz_OneClick_Optimizer.bat'),
    [string]$FixturePath = (Join-Path $PSScriptRoot 'fixtures\runner_fixture.bat')
)
$ErrorActionPreference = 'Stop'
$batPath = [IO.Path]::GetFullPath($BatPath)
$fixture = [IO.Path]::GetFullPath($FixturePath)
$bat = [IO.File]::ReadAllText($batPath)
$match = [regex]::Match($bat, '(?m)^set "RUNNER_TEMPLATE_B64=([A-Za-z0-9+/=]+)"\r?$')
if (-not $match.Success) { throw 'runner template missing' }
$template = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($match.Groups[1].Value))
$bytes = [IO.File]::ReadAllBytes($fixture)
$sha = [Security.Cryptography.SHA256]::Create()
try { $hash = [BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-', '') } finally { $sha.Dispose() }
$path64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($fixture))
$mode64 = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes(''))
$runner = $template.Replace('__PATH_B64__', $path64).Replace('__MODE_B64__', $mode64).Replace('__EXPECTED_SHA256__', $hash)
$encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($runner))
$probe = Join-Path $env:TEMP 'wifi5g-runner-fixture.ok'
if (Test-Path -LiteralPath $probe) { Remove-Item -LiteralPath $probe -Force }
& "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand $encoded
if (-not (Test-Path -LiteralPath $probe)) { throw 'runner fixture did not execute' }
$value = [IO.File]::ReadAllText($probe)
Remove-Item -LiteralPath $probe -Force
if ($value -cne 'RUNNER_OK') { throw 'runner fixture returned unexpected data' }
'RUNNER_INTEGRITY_OK'
