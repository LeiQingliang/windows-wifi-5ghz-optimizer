[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

$executionSurface = @(
    'tests\Test-Release.ps1',
    'tests\CiSafetyGate.ps1',
    'tests\OfflineExecutionSafety.QA.ps1',
    'tests\RepositoryQuality.QA.ps1',
    'tests\PairIntegrity.QA.ps1',
    'tests\Adversarial.QA.ps1',
    'tests\EnvironmentHardening.QA.ps1',
    'tests\RunnerIntegrity.QA.ps1',
    'tools\Test-ReleasePackage.ps1',
    'tools\New-ReleasePackage.ps1',
    'tools\Test-ReproducibleBuild.ps1',
    'tools\Build-Release.ps1'
)

$forbiddenCommands = @(
    'Set-NetAdapterAdvancedProperty', 'Reset-NetAdapterAdvancedProperty', 'Restart-NetAdapter',
    'Disable-NetAdapter', 'Enable-NetAdapter', 'Remove-NetAdapter', 'Rename-NetAdapter',
    'Set-NetAdapter', 'Set-CimInstance', 'Remove-CimInstance', 'Invoke-CimMethod',
    'Invoke-WebRequest', 'Invoke-RestMethod', 'Start-BitsTransfer', 'Start-Process',
    'curl', 'curl.exe', 'wget', 'wget.exe', 'bitsadmin',
    'netsh', 'netsh.exe', 'reg', 'reg.exe', 'sc.exe', 'schtasks', 'schtasks.exe',
    'powercfg', 'powercfg.exe', 'pnputil', 'pnputil.exe', 'devcon', 'devcon.exe',
    'runas', 'runas.exe', 'msiexec', 'msiexec.exe', 'winget', 'winget.exe'
)
$forbidden = @{}
foreach ($name in $forbiddenCommands) { $forbidden[$name.ToLowerInvariant()] = $true }

$harnessText = [IO.File]::ReadAllText((Join-Path $repositoryRoot 'tests\Test-Release.ps1'))
$harnessReferences = @([regex]::Matches($harnessText, "'([^'\r\n]+\.ps1)'") | ForEach-Object {
    [IO.Path]::GetFullPath((Join-Path $PSScriptRoot $_.Groups[1].Value)).Substring($repositoryRoot.Length + 1)
})
foreach ($reference in $harnessReferences) {
    Assert-True ($executionSurface -contains $reference) ('Offline safety audit omits a harness entrypoint: ' + $reference)
}

foreach ($relative in $executionSurface) {
    $path = Join-Path $repositoryRoot $relative
    Assert-True (Test-Path -LiteralPath $path -PathType Leaf) ('Offline execution surface is missing: ' + $relative)
    $tokens = $null
    $errors = $null
    $ast = [Management.Automation.Language.Parser]::ParseFile($path, [ref]$tokens, [ref]$errors)
    Assert-True ($errors.Count -eq 0) ('Cannot audit malformed offline script: ' + $relative)
    $commands = $ast.FindAll({ param($node) $node -is [Management.Automation.Language.CommandAst] }, $true)
    foreach ($command in $commands) {
        $name = $command.GetCommandName()
        if (-not [string]::IsNullOrWhiteSpace($name) -and $forbidden.ContainsKey($name.ToLowerInvariant())) {
            throw ('Hosted offline execution surface invokes forbidden command ' + $name + ' in ' + $relative + ' at line ' + $command.Extent.StartLineNumber + '.')
        }
    }
}

$adversarialPath = Join-Path $repositoryRoot 'tests\Adversarial.QA.ps1'
$adversarialText = [IO.File]::ReadAllText($adversarialPath)
Assert-True ($adversarialText.Contains("`$definitions = `$payload.Substring(0, `$payload.IndexOf('`$mutex = `$null'))")) 'Adversarial definition extraction boundary changed.'
$adversarialTokens = $null
$adversarialErrors = $null
$adversarialAst = [Management.Automation.Language.Parser]::ParseFile($adversarialPath, [ref]$adversarialTokens, [ref]$adversarialErrors)
$dynamicCommands = @($adversarialAst.FindAll({ param($node) $node -is [Management.Automation.Language.CommandAst] -and $node.GetCommandName() -in @('Invoke-Expression', 'iex') }, $true))
Assert-True ($dynamicCommands.Count -gt 0) 'Adversarial function-isolation checks are unexpectedly absent.'
foreach ($command in $dynamicCommands) {
    Assert-True ($command.Extent.Text.Trim() -ceq 'Invoke-Expression $definitions') ('Adversarial test dynamically executes unexpected text at line ' + $command.Extent.StartLineNumber + '.')
}

'OFFLINE_EXECUTION_SAFETY_OK'
