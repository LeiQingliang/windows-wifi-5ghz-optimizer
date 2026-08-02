[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$checks = @(
    (Join-Path $PSScriptRoot 'CiSafetyGate.ps1'),
    (Join-Path $PSScriptRoot 'OfflineExecutionSafety.QA.ps1'),
    (Join-Path $PSScriptRoot 'RepositoryQuality.QA.ps1'),
    (Join-Path $PSScriptRoot 'PairIntegrity.QA.ps1'),
    (Join-Path $PSScriptRoot 'Adversarial.QA.ps1'),
    (Join-Path $PSScriptRoot 'EnvironmentHardening.QA.ps1'),
    (Join-Path $PSScriptRoot 'RunnerIntegrity.QA.ps1'),
    (Join-Path $PSScriptRoot '..\tools\Test-ReleasePackage.ps1'),
    (Join-Path $PSScriptRoot '..\tools\Test-ReproducibleBuild.ps1')
)

foreach ($check in $checks) {
    Write-Host ('Running ' + [IO.Path]::GetFileName($check) + '...') -ForegroundColor Cyan
    & $check
}

'ALL_OFFLINE_RELEASE_TESTS_OK'
