param(
    [string]$MainPath = (Join-Path $PSScriptRoot '..\dist\WiFi_5GHz_OneClick_Optimizer.bat'),
    [string]$RestorePath = (Join-Path $PSScriptRoot '..\dist\WiFi_5GHz_Emergency_Restore.bat')
)
$ErrorActionPreference = 'Stop'

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Get-Parts([string]$Path) {
    $text = [IO.File]::ReadAllText([IO.Path]::GetFullPath($Path), [Text.Encoding]::UTF8)
    $runnerIndex = $text.IndexOf('set "RUNNER_TEMPLATE_B64=', [StringComparison]::Ordinal)
    Assert-True ($runnerIndex -gt 0) 'runner line missing'
    $outer = @($text -split '\r?\n' | Where-Object { $_ -like '"%PS_EXE%"*' })
    Assert-True ($outer.Count -eq 1) 'outer launcher line missing'
    $outerCode = $outer[0].Substring($outer[0].IndexOf('-Command "') + 10).TrimEnd('"')
    return [pscustomobject]@{
        Text = $text
        Preamble = $text.Substring(0, $runnerIndex)
        OuterCode = $outerCode
        Lines = [string[]]@($text -split '\r?\n')
    }
}

$main = Get-Parts -Path $MainPath
$restore = Get-Parts -Path $RestorePath
$required = @(
    'COR_ENABLE_PROFILING', 'COR_PROFILER', 'COR_PROFILER_PATH', 'COR_PROFILER_PATH_32', 'COR_PROFILER_PATH_64',
    'APPDOMAIN_MANAGER_ASM', 'APPDOMAIN_MANAGER_TYPE', 'APPDOMAIN_MANAGER_CONFIG_FILE',
    'COMPLUS_VERSION', 'COMPLUS_DefaultVersion', 'COMPLUS_OnlyUseLatestCLR', 'COMPLUS_ApplicationMigrationRuntimeActivationConfigPath',
    'COMPLUS_InstallRoot', 'COMPLUS_InstallRootArm64', 'COMPLUS_AltJit', 'COMPLUS_AltJitName', 'COMPLUS_AltJitNgen',
    'COMPLUS_JitName', 'COMPLUS_NGen_JitName', 'COMPLUS_GCName', 'COMPLUS_developerInstallation',
    'CORECLR_ENABLE_PROFILING', 'CORECLR_PROFILER_PATH_64', 'DOTNET_ENABLE_PROFILING', 'DOTNET_PROFILER_PATH_64',
    'DOTNET_STARTUP_HOOKS', 'DOTNET_DiagnosticPorts', 'DOTNET_ADDITIONAL_DEPS', 'DOTNET_SHARED_STORE',
    'DOTNET_HOST_PATH', 'DOTNET_ROOT', 'DOTNET_ROOT_X86', 'DOTNET_ROOT_X64', 'DOTNET_ROOT_ARM64', 'DOTNET_ROOT(x86)',
    'DEVPATH', 'PSModulePath', 'PSExecutionPolicyPreference'
)

foreach ($parts in @($main, $restore)) {
    foreach ($name in $required) {
        Assert-True ($parts.Preamble.IndexOf(('set "' + $name + '="'), [StringComparison]::OrdinalIgnoreCase) -ge 0) ('first-stage clear missing: ' + $name)
    }
    Assert-True ($parts.Preamble -match 'set COR_ >nul 2>&1\s*\r?\nif not errorlevel 1 exit /b 1' -and $parts.Preamble -match 'set COMPLUS_ >nul 2>&1\s*\r?\nif not errorlevel 1 exit /b 1' -and $parts.Preamble -match 'set APPDOMAIN_ >nul 2>&1\s*\r?\nif not errorlevel 1 exit /b 1') 'first-stage prefix rejection missing'
    Assert-True ($parts.Preamble -match 'set "ComSpec=%CMD_APPDIR%cmd\.exe"' -and $parts.Preamble -match 'set "PATH=%CMD_APPDIR%;' -and $parts.Preamble -match 'cd /d "%CMD_APPDIR%"') 'first-stage trusted environment reconstruction missing'
    Assert-True ($parts.OuterCode -match '\$psi\.FileName=\$nativeCmd' -and $parts.OuterCode -notmatch '\$psi\.FileName=\$nativePs' -and $parts.OuterCode -match '/d /e:on /v:off /s /c') 'UAC target is not sanitized native cmd with extensions forced on'
    Assert-True ($parts.OuterCode -match 'set COR_ >nul 2>&1&&\(exit /b 91\)' -and $parts.OuterCode -match 'set COMPLUS_ >nul 2>&1&&\(exit /b 92\)' -and $parts.OuterCode -match 'set APPDOMAIN_ >nul 2>&1&&\(exit /b 93\)') 'second-stage prefix rejection missing'
    $listMatch = [regex]::Match($parts.OuterCode, 'foreach\(\$n in ''([^'']+)''\.Split\('',''\)\)')
    Assert-True $listMatch.Success 'second-stage scrub list missing'
    $names = [string[]]@($listMatch.Groups[1].Value.Split(','))
    foreach ($name in $required) {
        Assert-True ($names -icontains $name) ('second-stage clear missing: ' + $name)
    }
}
Assert-True ($main.Preamble -notmatch '%~[1-9]|%[1-9]|%\*') 'external argument expansion remains in main BAT'

$systemDirectory = [Environment]::SystemDirectory
$windowsDirectory = [Environment]::GetFolderPath([Environment+SpecialFolder]::Windows)
$nativeCmd = [IO.Path]::Combine($systemDirectory, 'cmd.exe')
$nativePs = [IO.Path]::Combine($systemDirectory, 'WindowsPowerShell\v1.0\powershell.exe')
$tempRoot = Join-Path ([IO.Path]::GetTempPath()) ('wifi5g_env_qa_' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($tempRoot)
try {
    foreach ($case in @(@{ Name = 'main'; Parts = $main }, @{ Name = 'restore'; Parts = $restore })) {
        $runnerLine = 0
        while ($runnerLine -lt $case.Parts.Lines.Count -and $case.Parts.Lines[$runnerLine] -notlike 'set "RUNNER_TEMPLATE_B64=*') { $runnerLine++ }
        Assert-True ($runnerLine -gt 0 -and $runnerLine -lt $case.Parts.Lines.Count) 'fixture preamble boundary missing'
        $fixturePath = Join-Path $tempRoot ($case.Name + '.bat')
        $fixture = @($case.Parts.Lines[0..($runnerLine - 1)]) + @(
            'if defined COR_ENABLE_PROFILING exit /b 11',
            'if defined COR_PROFILER_PATH_64 exit /b 12',
            'if defined APPDOMAIN_MANAGER_ASM exit /b 13',
            'if defined COMPLUS_AltJitName exit /b 14',
            'if defined DOTNET_STARTUP_HOOKS exit /b 15',
            'if defined PSExecutionPolicyPreference exit /b 16',
            'echo PRE_CLR_SCRUB_OK',
            'exit /b 0'
        )
        [IO.File]::WriteAllLines($fixturePath, $fixture, (New-Object Text.UTF8Encoding($false)))
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = $nativeCmd
        $psi.Arguments = '/d /e:off /v:off /c ""' + $fixturePath + '""'
        $psi.UseShellExecute = $false
        $psi.RedirectStandardOutput = $true
        $psi.RedirectStandardError = $true
        foreach ($pair in @(
            @('COR_ENABLE_PROFILING', '1'), @('COR_PROFILER_PATH_64', 'C:\user\evil.dll'),
            @('APPDOMAIN_MANAGER_ASM', 'Evil'), @('COMPLUS_AltJitName', 'evil.dll'),
            @('DOTNET_STARTUP_HOOKS', 'C:\user\evil.dll'), @('PSExecutionPolicyPreference', 'Bypass'),
            @('SystemRoot', 'C:\user\fake'), @('windir', 'C:\user\fake'), @('ComSpec', 'C:\user\fake.exe'),
            @('PATH', 'C:\user'), @('PATHEXT', '.EVIL')
        )) { $psi.EnvironmentVariables[$pair[0]] = $pair[1] }
        $process = [Diagnostics.Process]::Start($psi)
        $stdout = $process.StandardOutput.ReadToEnd()
        $stderr = $process.StandardError.ReadToEnd()
        $process.WaitForExit()
        Assert-True ($process.ExitCode -eq 0 -and $stdout -match 'PRE_CLR_SCRUB_OK') ('first-stage dynamic scrub failed: ' + $case.Name + ' ' + $stderr)

        $unknownPsi = New-Object Diagnostics.ProcessStartInfo
        $unknownPsi.FileName = $psi.FileName
        $unknownPsi.Arguments = $psi.Arguments
        $unknownPsi.UseShellExecute = $false
        $unknownPsi.RedirectStandardOutput = $true
        $unknownPsi.RedirectStandardError = $true
        foreach ($key in @($psi.EnvironmentVariables.Keys)) { $unknownPsi.EnvironmentVariables[$key] = $psi.EnvironmentVariables[$key] }
        $unknownPsi.EnvironmentVariables['COMPLUS_QA_UNKNOWN'] = '1'
        $process = [Diagnostics.Process]::Start($unknownPsi)
        $stdout = $process.StandardOutput.ReadToEnd()
        $null = $process.StandardError.ReadToEnd()
        $process.WaitForExit()
        Assert-True ($process.ExitCode -eq 1 -and $stdout -notmatch 'PRE_CLR_SCRUB_OK') ('first-stage unknown COMPLUS was not rejected: ' + $case.Name + ' exit=' + $process.ExitCode + ' out=' + $stdout)
    }

    $listMatch = [regex]::Match($main.OuterCode, 'foreach\(\$n in ''([^'']+)''\.Split\('',''\)\)')
    $names = [string[]]@($listMatch.Groups[1].Value.Split(','))
    $q = [char]34
    $scrub = ''
    foreach ($name in $names) {
        if ($scrub) { $scrub += '&' }
        $scrub += 'set ' + $q + $name + '=' + $q
    }
    $scrub += '&ver >nul&set COR_ >nul 2>&1&&(exit /b 91)&ver >nul&set COMPLUS_ >nul 2>&1&&(exit /b 92)&ver >nul&set APPDOMAIN_ >nul 2>&1&&(exit /b 93)'
    $trustedPath = $systemDirectory + ';' + $windowsDirectory + ';' + [IO.Path]::Combine($systemDirectory, 'Wbem') + ';' + [IO.Path]::Combine($systemDirectory, 'WindowsPowerShell\v1.0')
    $scrub += '&set ' + $q + 'SystemRoot=' + $windowsDirectory + $q + '&set ' + $q + 'windir=' + $windowsDirectory + $q + '&set ' + $q + 'ComSpec=' + $nativeCmd + $q + '&set ' + $q + 'PATH=' + $trustedPath + $q + '&set ' + $q + 'PATHEXT=.COM;.EXE;.BAT;.CMD' + $q + '&set ' + $q + 'PSModulePath=' + [IO.Path]::Combine([IO.Path]::GetDirectoryName($nativePs), 'Modules') + $q
    $checker = "`$PSModuleAutoLoadingPreference='None';`$env:PSModulePath=[IO.Path]::Combine(`$PSHOME,'Modules');if(`$env:COR_ENABLE_PROFILING-or`$env:APPDOMAIN_MANAGER_ASM-or`$env:COMPLUS_AltJitName-or`$env:DOTNET_STARTUP_HOOKS){exit 71};if(`$env:SystemRoot-ine'$windowsDirectory'){exit 72};if(`$env:ComSpec-ine'$nativeCmd'){exit 73};if(`$env:PSModulePath-ine([IO.Path]::Combine(`$PSHOME,'Modules'))){exit 74};if([Environment]::CurrentDirectory-ine'$systemDirectory'){exit 75};if(`$env:COMPLUS_QA_UNKNOWN){exit 76};exit 0"
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($checker))
    $launch = $scrub + '&cd /d ' + $q + $systemDirectory + $q + '&&' + $q + $nativePs + $q + ' -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand ' + $encoded
    $psi = New-Object Diagnostics.ProcessStartInfo
    $psi.FileName = $nativeCmd
    $psi.Arguments = '/d /e:on /v:off /s /c ' + $q + $launch + $q
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    foreach ($key in @($psi.EnvironmentVariables.Keys)) {
        if ($key -match '^(?i:COR_|COMPLUS_|APPDOMAIN_)') { $psi.EnvironmentVariables.Remove($key) }
    }
    foreach ($pair in @(
        @('COR_ENABLE_PROFILING', '1'), @('COR_PROFILER_PATH_64', 'C:\user\evil.dll'),
        @('APPDOMAIN_MANAGER_ASM', 'Evil'), @('COMPLUS_AltJitName', 'evil.dll'),
        @('DOTNET_STARTUP_HOOKS', 'C:\user\evil.dll'), @('SystemRoot', 'C:\user\fake'),
        @('windir', 'C:\user\fake'), @('ComSpec', 'C:\user\fake.exe'), @('PATH', 'C:\user')
    )) { $psi.EnvironmentVariables[$pair[0]] = $pair[1] }
    $process = [Diagnostics.Process]::Start($psi)
    $knownOutput = $process.StandardOutput.ReadToEnd()
    $process.WaitForExit()
    Assert-True ($process.ExitCode -eq 0) ('second-stage dynamic scrub failed: ' + $process.ExitCode + ' out=' + $knownOutput)

    $unknownPsi = New-Object Diagnostics.ProcessStartInfo
    $unknownPsi.FileName = $psi.FileName
    $unknownPsi.Arguments = $psi.Arguments
    $unknownPsi.UseShellExecute = $false
    foreach ($key in @($psi.EnvironmentVariables.Keys)) { $unknownPsi.EnvironmentVariables[$key] = $psi.EnvironmentVariables[$key] }
    $unknownPsi.EnvironmentVariables['COMPLUS_QA_UNKNOWN'] = '1'
    $process = [Diagnostics.Process]::Start($unknownPsi)
    $process.WaitForExit()
    Assert-True ($process.ExitCode -eq 92) ('second-stage unknown COMPLUS was not rejected: ' + $process.ExitCode)

    $disabledExtensionsPsi = New-Object Diagnostics.ProcessStartInfo
    $disabledExtensionsPsi.FileName = $psi.FileName
    $disabledExtensionsPsi.Arguments = $psi.Arguments.Replace('/e:on', '/e:off')
    $disabledExtensionsPsi.UseShellExecute = $false
    $disabledExtensionsPsi.RedirectStandardOutput = $true
    $disabledExtensionsPsi.RedirectStandardError = $true
    foreach ($key in @($unknownPsi.EnvironmentVariables.Keys)) { $disabledExtensionsPsi.EnvironmentVariables[$key] = $unknownPsi.EnvironmentVariables[$key] }
    $process = [Diagnostics.Process]::Start($disabledExtensionsPsi)
    $disabledOutput = $process.StandardOutput.ReadToEnd()
    $disabledError = $process.StandardError.ReadToEnd()
    $process.WaitForExit()
    Assert-True ($process.ExitCode -ne 92) ('negative control unexpectedly rejected unknown COMPLUS with extensions disabled: out=' + $disabledOutput + ' err=' + $disabledError)
}
finally {
    if (Test-Path -LiteralPath $tempRoot) { Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue }
}

'ENVIRONMENT_HARDENING_QA_OK'
