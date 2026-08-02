param(
    [string]$MainPath = (Join-Path $PSScriptRoot '..\dist\WiFi_5GHz_OneClick_Optimizer.bat'),
    [string]$RestorePath = (Join-Path $PSScriptRoot '..\dist\WiFi_5GHz_Emergency_Restore.bat'),
    [string]$ExpectedMainHash = 'AA49F19C12F71CAE92A016BEA0E390519F107FAC7E1679EBCB487BB5592135A1',
    [string]$ExpectedRestoreHash = '09BAECC2010972F5D6D73F8689F85807A77C1BB8981AB7B604E40B5A8FC477A9'
)
$ErrorActionPreference = 'Stop'
function Get-Sha256([string]$Path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($Path))).Replace('-', '') } finally { $sha.Dispose() }
}
function Assert-True([bool]$Condition, [string]$Message) { if (-not $Condition) { throw $Message } }
$main = [IO.Path]::GetFullPath($MainPath)
$restore = [IO.Path]::GetFullPath($RestorePath)
Assert-True ((Get-Sha256 $main) -ceq $ExpectedMainHash) 'main hash mismatch'
Assert-True ((Get-Sha256 $restore) -ceq $ExpectedRestoreHash) 'restore hash mismatch'
$mainBytes = [IO.File]::ReadAllBytes($main)
$restoreBytes = [IO.File]::ReadAllBytes($restore)
Assert-True (-not ($mainBytes.Length -ge 3 -and $mainBytes[0] -eq 0xEF -and $mainBytes[1] -eq 0xBB -and $mainBytes[2] -eq 0xBF)) 'main has UTF-8 BOM'
Assert-True (-not ($restoreBytes.Length -ge 3 -and $restoreBytes[0] -eq 0xEF -and $restoreBytes[1] -eq 0xBB -and $restoreBytes[2] -eq 0xBF)) 'restore has UTF-8 BOM'
$mainText = [Text.Encoding]::UTF8.GetString($mainBytes)
$restoreText = [Text.Encoding]::UTF8.GetString($restoreBytes)
Assert-True (-not [regex]::IsMatch($mainText, '(?<!\r)\n') -and -not [regex]::IsMatch($restoreText, '(?<!\r)\n')) 'non-CRLF line ending found'
$mainPreamble = $mainText.Substring(0, $mainText.IndexOf('set "RUNNER_TEMPLATE_B64=', [StringComparison]::Ordinal))
$restorePreamble = $restoreText.Substring(0, $restoreText.IndexOf('set "RUNNER_TEMPLATE_B64=', [StringComparison]::Ordinal))
Assert-True ($restoreText -match ('set "EXPECTED_SHA256=' + $ExpectedMainHash + '"')) 'restore hash binding missing'
Assert-True ($restoreText -notmatch '(?im)^\s*call\b') 'CALL re-expansion remains'
Assert-True ($restoreText -notmatch '(?m)^"%MAIN%"' -and $restoreText -notmatch 'PAIR_EXPECTED_SHA256') 'restore still executes the main BAT by path'
$mainRunnerMatch = [regex]::Match($mainText, '(?m)^set "RUNNER_TEMPLATE_B64=([A-Za-z0-9+/=]+)"\r?$')
$restoreRunnerMatch = [regex]::Match($restoreText, '(?m)^set "RUNNER_TEMPLATE_B64=([A-Za-z0-9+/=]+)"\r?$')
Assert-True ($mainRunnerMatch.Success -and $restoreRunnerMatch.Success -and $mainRunnerMatch.Groups[1].Value -ceq $restoreRunnerMatch.Groups[1].Value) 'main and restore do not share the audited elevated runner'
$runner = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($restoreRunnerMatch.Groups[1].Value))
Assert-True ($runner -match '\$bytes=\[IO\.File\]::ReadAllBytes\(\$path\)' -and $runner -match '\$actual -cne \$expected' -and $runner -match '\[ScriptBlock\]::Create\(\$payload\)') 'elevated runner does not hash and execute the same captured bytes'
Assert-True ($runner.StartsWith("`$PSModuleAutoLoadingPreference='None'") -and $runner -match '\$env:PSModulePath=\[IO\.Path\]::Combine\(\$PSHOME,''Modules''\)') 'elevated runner does not pin module resolution before payload execution'
$restoreLine = @($restoreText -split '\r\n' | Where-Object { $_ -like '"%PS_EXE%"*' })
Assert-True ($restoreLine.Count -eq 1) 'restore checker command missing'
$restoreCode = $restoreLine[0].Substring($restoreLine[0].IndexOf('-Command "') + 10).TrimEnd('"')
$mainLine = @($mainText -split '\r\n' | Where-Object { $_ -like '"%PS_EXE%"*' })
Assert-True ($mainLine.Count -eq 1) 'main launcher command missing'
$mainCode = $mainLine[0].Substring($mainLine[0].IndexOf('-Command "') + 10).TrimEnd('"')
$tokens = $null
$errors = $null
[void][Management.Automation.Language.Parser]::ParseInput($restoreCode, [ref]$tokens, [ref]$errors)
Assert-True ($errors.Count -eq 0) ('restore checker AST failed: ' + $errors[0].Message)
$tokens = $null
$errors = $null
[void][Management.Automation.Language.Parser]::ParseInput($mainCode, [ref]$tokens, [ref]$errors)
Assert-True ($errors.Count -eq 0) ('main launcher AST failed: ' + $errors[0].Message)
Assert-True ($restoreCode -match '\$PSModuleAutoLoadingPreference=''None''' -and $restoreCode -match '\$bytes=\[IO\.File\]::ReadAllBytes\(\$env:MAIN\)' -and $restoreCode -match '\$actual -cne \$expected' -and $restoreCode -match "GetBytes\('--restore'\)" -and $restoreCode -match 'ProcessStartInfo') 'restore checker does not bind the fixed hash to its elevated runner'
Assert-True ($mainPreamble -match 'set "CMD_APPDIR=%__APPDIR__%"' -and $restorePreamble -match 'set "CMD_APPDIR=%__APPDIR__%"' -and $mainPreamble -notmatch 'set "PS_EXE=%SystemRoot%|PROCESSOR_ARCHITEW6432' -and $restorePreamble -notmatch 'set "PS_EXE=%SystemRoot%|PROCESSOR_ARCHITEW6432') 'bootstrap executable path still trusts overridable environment variables'
foreach ($environmentName in @('COR_ENABLE_PROFILING', 'COR_PROFILER_PATH_64', 'APPDOMAIN_MANAGER_ASM', 'APPDOMAIN_MANAGER_CONFIG_FILE', 'COMPLUS_VERSION', 'COMPLUS_AltJitName', 'CORECLR_ENABLE_PROFILING', 'DOTNET_STARTUP_HOOKS', 'PSModulePath')) {
    $clearText = 'set "' + $environmentName + '="'
    Assert-True ($mainPreamble.IndexOf($clearText, [StringComparison]::OrdinalIgnoreCase) -ge 0 -and $restorePreamble.IndexOf($clearText, [StringComparison]::OrdinalIgnoreCase) -ge 0) ('paired pre-CLR environment clear missing: ' + $environmentName)
}
Assert-True ($mainPreamble -notmatch '%~[1-9]|%[1-9]|%\*' -and $mainCode -match '\$psi\.FileName=\$nativeCmd' -and $restoreCode -match '\$psi\.FileName=\$nativeCmd' -and ($mainCode + $restoreCode) -notmatch '\$psi\.FileName=\$nativePs' -and $mainCode -match '/d /e:on /v:off /s /c' -and $restoreCode -match '/d /e:on /v:off /s /c') 'argument injection or managed UAC target remains'
Assert-True ((@($mainText -split '\r\n' | ForEach-Object { $_.Length } | Measure-Object -Maximum).Maximum -lt 8191) -and (@($restoreText -split '\r\n' | ForEach-Object { $_.Length } | Measure-Object -Maximum).Maximum -lt 8191)) 'CMD line length limit exceeded'
Assert-True (($mainCode + $restoreCode + $runner) -notmatch '(?i)\bNew-Object\b|\bStart-Process\b|GetTypeFromProgID|ComObject|WScript\.Shell' -and ($mainText + $restoreText) -notmatch '(?i)GetTypeFromProgID|ComObject|WScript\.Shell') 'pre-integrity or elevated loader retains an unsafe dynamic resolution path'
'FINAL_PAIR_QA_OK'
