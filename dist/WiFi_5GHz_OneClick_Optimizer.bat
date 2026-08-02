@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "COR_ENABLE_PROFILING="
set "COR_PROFILER="
set "COR_PROFILER_PATH="
set "COR_PROFILER_PATH_32="
set "COR_PROFILER_PATH_64="
set "COR_PROFILER_PATH_ARM32="
set "COR_PROFILER_PATH_ARM64="
set "CORECLR_ENABLE_PROFILING="
set "CORECLR_PROFILER="
set "CORECLR_PROFILER_PATH="
set "CORECLR_PROFILER_PATH_32="
set "CORECLR_PROFILER_PATH_64="
set "CORECLR_PROFILER_PATH_ARM32="
set "CORECLR_PROFILER_PATH_ARM64="
set "DOTNET_ENABLE_PROFILING="
set "DOTNET_PROFILER="
set "DOTNET_PROFILER_PATH="
set "DOTNET_PROFILER_PATH_32="
set "DOTNET_PROFILER_PATH_64="
set "DOTNET_PROFILER_PATH_ARM32="
set "DOTNET_PROFILER_PATH_ARM64="
set "DOTNET_STARTUP_HOOKS="
set "DOTNET_DiagnosticPorts="
set "DOTNET_DefaultDiagnosticPortSuspend="
set "DOTNET_ADDITIONAL_DEPS="
set "DOTNET_SHARED_STORE="
set "DOTNET_SERVICING="
set "DOTNET_HOST_PATH="
set "DOTNET_ROOT="
set "DOTNET_ROOT_X86="
set "DOTNET_ROOT_X64="
set "DOTNET_ROOT_ARM64="
set "DOTNET_ROOT(x86)="
set "APPDOMAIN_MANAGER_ASM="
set "APPDOMAIN_MANAGER_TYPE="
set "APPDOMAIN_MANAGER_CONFIG_FILE="
set "COMPLUS_VERSION="
set "COMPLUS_DefaultVersion="
set "COMPLUS_OnlyUseLatestCLR="
set "COMPLUS_ApplicationMigrationRuntimeActivationConfigPath="
set "COMPLUS_InstallRoot="
set "COMPLUS_InstallRootArm64="
set "COMPLUS_ProfAPI_ProfilerCompatibilitySetting="
set "COMPLUS_AltJit="
set "COMPLUS_AltJitName="
set "COMPLUS_AltJitNgen="
set "COMPLUS_JitName="
set "COMPLUS_NGen_JitName="
set "COMPLUS_GCName="
set "COMPLUS_developerInstallation="
set "DEVPATH="
set "PSModulePath="
set "PSExecutionPolicyPreference="
ver >nul
set COR_ >nul 2>&1
if not errorlevel 1 exit /b 1
ver >nul
set COMPLUS_ >nul 2>&1
if not errorlevel 1 exit /b 1
ver >nul
set APPDOMAIN_ >nul 2>&1
if not errorlevel 1 exit /b 1
set "BAT_SELF=%~f0"
set "BAT_MODE="
set "CMD_APPDIR=%__APPDIR__%"
set "PS_EXE="
if /I "%CMD_APPDIR:~-9%"=="System32\" set "PS_EXE=%CMD_APPDIR%WindowsPowerShell\v1.0\powershell.exe"
if /I "%CMD_APPDIR:~-9%"=="SysWOW64\" set "PS_EXE=%CMD_APPDIR:~0,-9%Sysnative\WindowsPowerShell\v1.0\powershell.exe"
if not defined PS_EXE exit /b 1
if not exist "%PS_EXE%" exit /b 1
for %%I in ("%CMD_APPDIR%..") do set "SystemRoot=%%~fI"
set "windir=%SystemRoot%"
set "ComSpec=%CMD_APPDIR%cmd.exe"
set "PATH=%CMD_APPDIR%;%SystemRoot%;%SystemRoot%\System32\Wbem;%SystemRoot%\System32\WindowsPowerShell\v1.0"
set "PATHEXT=.COM;.EXE;.BAT;.CMD"
cd /d "%CMD_APPDIR%" || exit /b 1
set "RUNNER_TEMPLATE_B64=JABQAFMATQBvAGQAdQBsAGUAQQB1AHQAbwBMAG8AYQBkAGkAbgBnAFAAcgBlAGYAZQByAGUAbgBjAGUAPQAnAE4AbwBuAGUAJwAKACQAZQBuAHYAOgBQAFMATQBvAGQAdQBsAGUAUABhAHQAaAA9AFsASQBPAC4AUABhAHQAaABdADoAOgBDAG8AbQBiAGkAbgBlACgAJABQAFMASABPAE0ARQAsACcATQBvAGQAdQBsAGUAcwAnACkACgAkAEUAcgByAG8AcgBBAGMAdABpAG8AbgBQAHIAZQBmAGUAcgBlAG4AYwBlAD0AJwBTAHQAbwBwACcACgBmAHUAbgBjAHQAaQBvAG4AIABTAGgAbwB3AC0AUgB1AG4AbgBlAHIARQByAHIAbwByACgAWwBzAHQAcgBpAG4AZwBdACQAVABlAHgAdAApAHsAdAByAHkAewAkAG4AdQBsAGwAPQBbAFIAZQBmAGwAZQBjAHQAaQBvAG4ALgBBAHMAcwBlAG0AYgBsAHkAXQA6ADoATABvAGEAZAAoACcAUAByAGUAcwBlAG4AdABhAHQAaQBvAG4ARgByAGEAbQBlAHcAbwByAGsALAAgAFYAZQByAHMAaQBvAG4APQA0AC4AMAAuADAALgAwACwAIABDAHUAbAB0AHUAcgBlAD0AbgBlAHUAdAByAGEAbAAsACAAUAB1AGIAbABpAGMASwBlAHkAVABvAGsAZQBuAD0AMwAxAGIAZgAzADgANQA2AGEAZAAzADYANABlADMANQAnACkAOwBbAHYAbwBpAGQAXQBbAFMAeQBzAHQAZQBtAC4AVwBpAG4AZABvAHcAcwAuAE0AZQBzAHMAYQBnAGUAQgBvAHgAXQA6ADoAUwBoAG8AdwAoACQAVABlAHgAdAAsACcANQBHAEgAegAgAFcAaQBGAGkAIACJW2hRGE8WUycALABbAFMAeQBzAHQAZQBtAC4AVwBpAG4AZABvAHcAcwAuAE0AZQBzAHMAYQBnAGUAQgBvAHgAQgB1AHQAdABvAG4AXQA6ADoATwBLACwAWwBTAHkAcwB0AGUAbQAuAFcAaQBuAGQAbwB3AHMALgBNAGUAcwBzAGEAZwBlAEIAbwB4AEkAbQBhAGcAZQBdADoAOgBFAHIAcgBvAHIAKQB9AGMAYQB0AGMAaAB7AH0AfQAKAHQAcgB5AHsACgAgACAAIAAgACQAcABhAHQAaAA9AFsAVABlAHgAdAAuAEUAbgBjAG8AZABpAG4AZwBdADoAOgBVAFQARgA4AC4ARwBlAHQAUwB0AHIAaQBuAGcAKABbAEMAbwBuAHYAZQByAHQAXQA6ADoARgByAG8AbQBCAGEAcwBlADYANABTAHQAcgBpAG4AZwAoACcAXwBfAFAAQQBUAEgAXwBCADYANABfAF8AJwApACkACgAgACAAIAAgACQAZQBuAHYAOgBCAEEAVABfAE0ATwBEAEUAPQBbAFQAZQB4AHQALgBFAG4AYwBvAGQAaQBuAGcAXQA6ADoAVQBUAEYAOAAuAEcAZQB0AFMAdAByAGkAbgBnACgAWwBDAG8AbgB2AGUAcgB0AF0AOgA6AEYAcgBvAG0AQgBhAHMAZQA2ADQAUwB0AHIAaQBuAGcAKAAnAF8AXwBNAE8ARABFAF8AQgA2ADQAXwBfACcAKQApAAoAIAAgACAAIAAkAGUAeABwAGUAYwB0AGUAZAA9ACcAXwBfAEUAWABQAEUAQwBUAEUARABfAFMASABBADIANQA2AF8AXwAnAAoAIAAgACAAIABpAGYAKABbAHMAdAByAGkAbgBnAF0AOgA6AEkAcwBOAHUAbABsAE8AcgBXAGgAaQB0AGUAUwBwAGEAYwBlACgAJABwAGEAdABoACkALQBvAHIAIAAkAGUAeABwAGUAYwB0AGUAZAAgAC0AbgBvAHQAbQBhAHQAYwBoACAAJwBeAFsAMAAtADkAQQAtAEYAXQB7ADYANAB9ACQAJwApAHsAdABoAHIAbwB3ACAAJwAvVKhSwlNwZeBlSGUnAH0ACgAgACAAIAAgACQAYgB5AHQAZQBzAD0AWwBJAE8ALgBGAGkAbABlAF0AOgA6AFIAZQBhAGQAQQBsAGwAQgB5AHQAZQBzACgAJABwAGEAdABoACkACgAgACAAIAAgACQAcwBoAGEAPQBbAFMAZQBjAHUAcgBpAHQAeQAuAEMAcgB5AHAAdABvAGcAcgBhAHAAaAB5AC4AUwBIAEEAMgA1ADYAXQA6ADoAQwByAGUAYQB0AGUAKAApAAoAIAAgACAAIAB0AHIAeQB7ACQAYQBjAHQAdQBhAGwAPQBbAEIAaQB0AEMAbwBuAHYAZQByAHQAZQByAF0AOgA6AFQAbwBTAHQAcgBpAG4AZwAoACQAcwBoAGEALgBDAG8AbQBwAHUAdABlAEgAYQBzAGgAKAAkAGIAeQB0AGUAcwApACkALgBSAGUAcABsAGEAYwBlACgAJwAtACcALAAnACcAKQB9AGYAaQBuAGEAbABsAHkAewAkAHMAaABhAC4ARABpAHMAcABvAHMAZQAoACkAfQAKACAAIAAgACAAaQBmACgAJABhAGMAdAB1AGEAbAAgAC0AYwBuAGUAIAAkAGUAeABwAGUAYwB0AGUAZAApAHsAdABoAHIAbwB3ACAAJwChewZ0WFRueKSLH2f0lRqBLGeHZfZO0VMfddhTFlMM//Jd0mLdfmdiTIgnAH0ACgAgACAAIAAgACQAdABlAHgAdAA9AFsAVABlAHgAdAAuAFUAVABGADgARQBuAGMAbwBkAGkAbgBnAF0AOgA6AG4AZQB3ACgAJABmAGEAbABzAGUALAAkAHQAcgB1AGUAKQAuAEcAZQB0AFMAdAByAGkAbgBnACgAJABiAHkAdABlAHMAKQAKACAAIAAgACAAJABtAGEAcgBrAGUAcgBzAD0AWwByAGUAZwBlAHgAXQA6ADoATQBhAHQAYwBoAGUAcwAoACQAdABlAHgAdAAsACcAKAA/AG0AKQBeADoAXwBfAFcASQBGAEkANQBHAF8AUwBBAEYARQBfAFAAUwBfADYARAA0AEMAMgBBADkAMQBfAF8AXAByAD8AJAAnACkACgAgACAAIAAgAGkAZgAoACQAbQBhAHIAawBlAHIAcwAuAEMAbwB1AG4AdAAgAC0AbgBlACAAMQApAHsAdABoAHIAbwB3ACAAJwAagSxnfY93gwdosIvgZUhlJwB9AAoAIAAgACAAIAAkAHAAYQB5AGwAbwBhAGQAPQAkAHQAZQB4AHQALgBTAHUAYgBzAHQAcgBpAG4AZwAoACQAbQBhAHIAawBlAHIAcwBbADAAXQAuAEkAbgBkAGUAeAArACQAbQBhAHIAawBlAHIAcwBbADAAXQAuAEwAZQBuAGcAdABoACkALgBUAHIAaQBtAFMAdABhAHIAdAAoACIAYAByACIALAAiAGAAbgAiACkACgAgACAAIAAgACYAIAAoAFsAUwBjAHIAaQBwAHQAQgBsAG8AYwBrAF0AOgA6AEMAcgBlAGEAdABlACgAJABwAGEAeQBsAG8AYQBkACkAKQAKAH0ACgBjAGEAdABjAGgAewAKACAAIAAgACAAUwBoAG8AdwAtAFIAdQBuAG4AZQByAEUAcgByAG8AcgAgACgAJwAagSxnjFt0ZSdgwGjlZzFZJY0M/zV1EYG+i25/KmeriO5POWUCMCcAKwBbAEUAbgB2AGkAcgBvAG4AbQBlAG4AdABdADoAOgBOAGUAdwBMAGkAbgBlACsAWwBzAHQAcgBpAG4AZwBdACQAXwAuAEUAeABjAGUAcAB0AGkAbwBuAC4ATQBlAHMAcwBhAGcAZQApAAoAIAAgACAAIABlAHgAaQB0ACAAOQAKAH0ACgA="
"%PS_EXE%" -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$PSModuleAutoLoadingPreference='None';$env:PSModulePath=[IO.Path]::Combine($PSHOME,'Modules');$ErrorActionPreference='Stop';try{$systemDirectory=[Environment]::SystemDirectory;$windowsDirectory=[Environment]::GetFolderPath([Environment+SpecialFolder]::Windows);$nativePs=[IO.Path]::Combine($systemDirectory,'WindowsPowerShell\v1.0\powershell.exe');$nativeCmd=[IO.Path]::Combine($systemDirectory,'cmd.exe');if([string]::IsNullOrWhiteSpace($windowsDirectory)-or-not [IO.Path]::IsPathRooted($windowsDirectory)-or-not [IO.File]::Exists($nativePs)-or-not [IO.File]::Exists($nativeCmd)){throw '找不到系统命令组件'};$sha=[Security.Cryptography.SHA256]::Create();try{$hash=[BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($env:BAT_SELF))).Replace('-','')}finally{$sha.Dispose()};if($env:PAIR_EXPECTED_SHA256 -and $hash -cne $env:PAIR_EXPECTED_SHA256){throw '配套恢复脚本校验失败'};$template=[Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($env:RUNNER_TEMPLATE_B64));$path64=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($env:BAT_SELF));$mode64=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($env:BAT_MODE));$runner=$template.Replace('__PATH_B64__',$path64).Replace('__MODE_B64__',$mode64).Replace('__EXPECTED_SHA256__',$hash);$encoded=[Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($runner));$q=[char]34;$scrub='';foreach($n in 'COR_ENABLE_PROFILING,COR_PROFILER,COR_PROFILER_PATH,COR_PROFILER_PATH_32,COR_PROFILER_PATH_64,COR_PROFILER_PATH_ARM32,COR_PROFILER_PATH_ARM64,CORECLR_ENABLE_PROFILING,CORECLR_PROFILER,CORECLR_PROFILER_PATH,CORECLR_PROFILER_PATH_32,CORECLR_PROFILER_PATH_64,CORECLR_PROFILER_PATH_ARM32,CORECLR_PROFILER_PATH_ARM64,DOTNET_ENABLE_PROFILING,DOTNET_PROFILER,DOTNET_PROFILER_PATH,DOTNET_PROFILER_PATH_32,DOTNET_PROFILER_PATH_64,DOTNET_PROFILER_PATH_ARM32,DOTNET_PROFILER_PATH_ARM64,DOTNET_STARTUP_HOOKS,DOTNET_DiagnosticPorts,DOTNET_DefaultDiagnosticPortSuspend,DOTNET_ADDITIONAL_DEPS,DOTNET_SHARED_STORE,DOTNET_SERVICING,DOTNET_HOST_PATH,DOTNET_ROOT,DOTNET_ROOT_X86,DOTNET_ROOT_X64,DOTNET_ROOT_ARM64,DOTNET_ROOT(x86),APPDOMAIN_MANAGER_ASM,APPDOMAIN_MANAGER_TYPE,APPDOMAIN_MANAGER_CONFIG_FILE,COMPLUS_VERSION,COMPLUS_DefaultVersion,COMPLUS_OnlyUseLatestCLR,COMPLUS_ApplicationMigrationRuntimeActivationConfigPath,COMPLUS_InstallRoot,COMPLUS_InstallRootArm64,COMPLUS_ProfAPI_ProfilerCompatibilitySetting,COMPLUS_AltJit,COMPLUS_AltJitName,COMPLUS_AltJitNgen,COMPLUS_JitName,COMPLUS_NGen_JitName,COMPLUS_GCName,COMPLUS_developerInstallation,DEVPATH,PSModulePath,PSExecutionPolicyPreference'.Split(',')){if($scrub){$scrub+='&'};$scrub+='set '+$q+$n+'='+$q};$scrub+='&ver >nul&set COR_ >nul 2>&1&&(exit /b 91)&ver >nul&set COMPLUS_ >nul 2>&1&&(exit /b 92)&ver >nul&set APPDOMAIN_ >nul 2>&1&&(exit /b 93)';$trustedPath=$systemDirectory+';'+$windowsDirectory+';'+[IO.Path]::Combine($systemDirectory,'Wbem')+';'+[IO.Path]::Combine($systemDirectory,'WindowsPowerShell\v1.0');$scrub+='&set '+$q+'SystemRoot='+$windowsDirectory+$q+'&set '+$q+'windir='+$windowsDirectory+$q+'&set '+$q+'ComSpec='+$nativeCmd+$q+'&set '+$q+'PATH='+$trustedPath+$q+'&set '+$q+'PATHEXT=.COM;.EXE;.BAT;.CMD'+$q+'&set '+$q+'PSModulePath='+[IO.Path]::Combine($PSHOME,'Modules')+$q;$launch=$scrub+'&cd /d '+$q+$systemDirectory+$q+'&&'+$q+$nativePs+$q+' -NoLogo -NoProfile -ExecutionPolicy Bypass -EncodedCommand '+$encoded;$psi=[Diagnostics.ProcessStartInfo]::new();$psi.FileName=$nativeCmd;$psi.Arguments='/d /e:on /v:off /s /c '+$q+$launch+$q;$principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent());if($principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)){$psi.UseShellExecute=$false;$process=[Diagnostics.Process]::Start($psi);$process.WaitForExit();exit $process.ExitCode};$psi.UseShellExecute=$true;$psi.Verb='runas';$null=[Diagnostics.Process]::Start($psi)}catch{try{$null=[Reflection.Assembly]::Load('PresentationFramework, Version=4.0.0.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35');[void][System.Windows.MessageBox]::Show('完整性检查未通过，或没有获得管理员权限；电脑设置未被修改。','5GHz WiFi 安全优化',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Warning)}catch{};exit 1}"
exit /b
:__WIFI5G_SAFE_PS_6D4C2A91__
$PSModuleAutoLoadingPreference = 'None'
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$trustedModuleRoot = [IO.Path]::GetFullPath([IO.Path]::Combine($PSHOME, 'Modules'))
$trustedModulePrefix = $trustedModuleRoot + [IO.Path]::DirectorySeparatorChar
$env:PSModulePath = $trustedModuleRoot
foreach ($moduleName in @('Microsoft.PowerShell.Utility', 'Microsoft.PowerShell.Management', 'CimCmdlets', 'NetAdapter')) {
    $moduleManifest = [IO.Path]::GetFullPath([IO.Path]::Combine($trustedModuleRoot, $moduleName, $moduleName + '.psd1'))
    if (-not $moduleManifest.StartsWith($trustedModulePrefix, [StringComparison]::OrdinalIgnoreCase) -or -not [IO.File]::Exists($moduleManifest)) {
        throw ('缺少受信任的 Windows 系统模块：' + $moduleName)
    }
    $null = Microsoft.PowerShell.Core\Import-Module -Name $moduleManifest -Force -ErrorAction Stop
}
$pnpManifest = [IO.Path]::GetFullPath([IO.Path]::Combine($trustedModuleRoot, 'PnpDevice', 'PnpDevice.psd1'))
if ($pnpManifest.StartsWith($trustedModulePrefix, [StringComparison]::OrdinalIgnoreCase) -and [IO.File]::Exists($pnpManifest)) {
    $null = Microsoft.PowerShell.Core\Import-Module -Name $pnpManifest -Force -ErrorAction Stop
}
$netshPath = [IO.Path]::Combine([Environment]::SystemDirectory, 'netsh.exe')
if (-not [IO.File]::Exists($netshPath)) { throw '缺少 Windows 无线网络检测组件' }
$mode = [string]$env:BAT_MODE
$scriptVersion = '4.1'
$commonData = [Environment]::GetFolderPath([Environment+SpecialFolder]::CommonApplicationData)
$dataDirectory = Join-Path $commonData 'WiFi5GOptimizerSafeV41'
$pendingPath = Join-Path $dataDirectory 'pending.json'
$successPath = Join-Path $dataDirectory 'last-success.json'
$logPath = Join-Path $dataDirectory 'last-result.txt'
$script:storageReady = $false

function Show-Popup {
    param([string]$Text, [string]$Title, [int]$Icon = 64)
    try {
        $null = [Reflection.Assembly]::Load('PresentationFramework, Version=4.0.0.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35')
        $image = if ($Icon -eq 16) { [System.Windows.MessageBoxImage]::Error } elseif ($Icon -eq 48) { [System.Windows.MessageBoxImage]::Warning } else { [System.Windows.MessageBoxImage]::Information }
        [void][System.Windows.MessageBox]::Show($Text, $Title, [System.Windows.MessageBoxButton]::OK, $image)
    }
    catch {
        try { Write-Host ($Title + ': ' + $Text) } catch {}
    }
}

function Test-ReparsePoint {
    param([string]$Path)
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    return ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0
}

function Assert-DataFilePath {
    param([string]$Path)
    $full = [IO.Path]::GetFullPath($Path)
    $allowed = @(
        [IO.Path]::GetFullPath($pendingPath),
        [IO.Path]::GetFullPath($successPath),
        [IO.Path]::GetFullPath($logPath)
    )
    if (-not ($allowed -ccontains $full)) {
        throw '数据文件路径不在安全白名单中'
    }
    if (-not $script:storageReady -or -not (Test-Path -LiteralPath $dataDirectory -PathType Container) -or (Test-ReparsePoint -Path $dataDirectory)) {
        throw '安全恢复目录不可用'
    }
}

function Test-DirectoryAclSecure {
    param([string]$Path)
    try {
        $acl = [IO.Directory]::GetAccessControl($Path, [Security.AccessControl.AccessControlSections]::Owner -bor [Security.AccessControl.AccessControlSections]::Access)
        $owner = [string]$acl.GetOwner([Security.Principal.SecurityIdentifier])
        if (@('S-1-5-32-544', 'S-1-5-18') -notcontains $owner -or -not $acl.AreAccessRulesProtected) { return $false }
        $rules = @($acl.GetAccessRules($true, $true, [Security.Principal.SecurityIdentifier]))
        if ($rules.Count -lt 2) { return $false }
        foreach ($rule in $rules) {
            if ($rule.AccessControlType -ne [Security.AccessControl.AccessControlType]::Allow -or @('S-1-5-32-544', 'S-1-5-18') -notcontains [string]$rule.IdentityReference) { return $false }
        }
        return $true
    }
    catch {
        return $false
    }
}

function Initialize-DataDirectory {
    if ([string]::IsNullOrWhiteSpace($commonData) -or -not [IO.Path]::IsPathRooted($commonData)) {
        throw '无法定位 Windows 公共数据目录'
    }
    try {
        $admins = New-Object Security.Principal.SecurityIdentifier('S-1-5-32-544')
        $system = New-Object Security.Principal.SecurityIdentifier('S-1-5-18')
        $acl = New-Object Security.AccessControl.DirectorySecurity
        $acl.SetOwner($admins)
        $acl.SetAccessRuleProtection($true, $false)
        $inheritance = [Security.AccessControl.InheritanceFlags]::ContainerInherit -bor [Security.AccessControl.InheritanceFlags]::ObjectInherit
        $propagation = [Security.AccessControl.PropagationFlags]::None
        $allow = [Security.AccessControl.AccessControlType]::Allow
        [void]$acl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule($admins, 'FullControl', $inheritance, $propagation, $allow)))
        [void]$acl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule($system, 'FullControl', $inheritance, $propagation, $allow)))
        if (Test-Path -LiteralPath $dataDirectory) {
            if (-not (Test-Path -LiteralPath $dataDirectory -PathType Container) -or (Test-ReparsePoint -Path $dataDirectory)) { throw '恢复目录不是普通文件夹' }
            if (-not (Test-DirectoryAclSecure -Path $dataDirectory)) { throw '恢复目录由不可信权限预先创建' }
        }
        else {
            [void][IO.Directory]::CreateDirectory($dataDirectory, $acl)
        }
        if (Test-ReparsePoint -Path $dataDirectory) { throw '恢复目录是重解析点' }
        if (-not (Test-DirectoryAclSecure -Path $dataDirectory)) { throw '恢复目录创建期间权限不一致' }
        [IO.Directory]::SetAccessControl($dataDirectory, $acl)
        if (-not (Test-DirectoryAclSecure -Path $dataDirectory)) {
            throw '恢复目录权限校验失败'
        }
    }
    catch {
        throw ('无法保护恢复目录，已拒绝修改网卡：' + [string]$_.Exception.Message)
    }
    $script:storageReady = $true
}

function Write-Log {
    param([string]$Text)
    try {
        Assert-DataFilePath -Path $logPath
        $content = [DateTime]::Now.ToString('yyyy-MM-dd HH:mm:ss') + [Environment]::NewLine + $Text
        [IO.File]::WriteAllText($logPath, $content, (New-Object Text.UTF8Encoding($true)))
    }
    catch {
    }
}

function Write-JsonAtomic {
    param([string]$Path, $Value)
    Assert-DataFilePath -Path $Path
    $directory = [IO.Path]::GetDirectoryName($Path)
    $temporary = Join-Path $directory (([IO.Path]::GetFileName($Path)) + '.' + [guid]::NewGuid().ToString('N') + '.tmp')
    $backup = $null
    $writeVerified = $false
    $stream = $null
    try {
        $json = $Value | ConvertTo-Json -Depth 10 -Compress
        $bytes = (New-Object Text.UTF8Encoding($false)).GetBytes($json)
        if ($bytes.Length -le 0 -or $bytes.Length -gt 65536) { throw '恢复记录大小异常' }
        $stream = New-Object IO.FileStream($temporary, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write, [IO.FileShare]::None, 4096, [IO.FileOptions]::WriteThrough)
        try {
            $stream.Write($bytes, 0, $bytes.Length)
            $stream.Flush($true)
        }
        finally {
            $stream.Dispose()
            $stream = $null
        }
        if (Test-Path -LiteralPath $Path) {
            $existing = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
            if (($existing.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or $existing.PSIsContainer) { throw '恢复记录目标不是普通文件' }
            $backup = Join-Path $directory (([IO.Path]::GetFileName($Path)) + '.' + [guid]::NewGuid().ToString('N') + '.bak')
            [IO.File]::Replace($temporary, $Path, $backup, $true)
        }
        else {
            [IO.File]::Move($temporary, $Path)
        }
        $written = [IO.File]::ReadAllBytes($Path)
        if ($written.Length -ne $bytes.Length) { throw '恢复记录写后长度校验失败' }
        for ($i = 0; $i -lt $bytes.Length; $i++) {
            if ($written[$i] -ne $bytes[$i]) { throw '恢复记录写后内容校验失败' }
        }
        $writeVerified = $true
    }
    finally {
        if (Test-Path -LiteralPath $temporary) {
            Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue
        }
        if ($writeVerified -and -not [string]::IsNullOrWhiteSpace([string]$backup) -and (Test-Path -LiteralPath $backup)) {
            Remove-Item -LiteralPath $backup -Force -ErrorAction SilentlyContinue
        }
    }
}

function Read-JsonFile {
    param([string]$Path)
    Assert-DataFilePath -Path $Path
    if (-not (Test-Path -LiteralPath $Path)) {
        return $null
    }
    $item = Get-Item -LiteralPath $Path -Force -ErrorAction Stop
    if (($item.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0 -or $item.Length -le 0 -or $item.Length -gt 65536) {
        throw '恢复快照文件类型或大小无效'
    }
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
    if ([string]::IsNullOrWhiteSpace($text)) {
        throw '恢复快照为空'
    }
    return $text | ConvertFrom-Json -ErrorAction Stop
}

function Get-PhysicalWifiAdapters {
    $result = @()
    try {
        $items = @(Get-CimInstance -Namespace 'root/StandardCimv2' -ClassName 'MSFT_NetAdapter' -ErrorAction Stop | Where-Object {
            $_.HardwareInterface -and (([int]$_.NdisPhysicalMedium -eq 9) -or ([int]$_.InterfaceType -eq 71))
        })
        foreach ($item in $items) {
            try {
                $result += Get-NetAdapter -InterfaceIndex ([int]$item.InterfaceIndex) -ErrorAction Stop
            }
            catch {
            }
        }
    }
    catch {
    }
    if ($result.Count -eq 0) {
        try {
            $result = @(Get-NetAdapter -Physical -ErrorAction Stop | Where-Object { [int]$_.InterfaceType -eq 71 })
        }
        catch {
        }
    }
    return @($result | Sort-Object -Property ifIndex -Unique)
}

function Get-AdapterByGuid {
    param([string]$InterfaceGuid)
    $guid = ([string]$InterfaceGuid).Trim('{}')
    try {
        return Get-PhysicalWifiAdapters | Where-Object {
            ([string]$_.InterfaceGuid).Trim('{}') -ieq $guid
        } | Select-Object -First 1
    }
    catch {
        return $null
    }
}

function Get-AdapterPnpId {
    param($Adapter)
    $pnpId = [string]$Adapter.PnPDeviceID
    if (-not [string]::IsNullOrWhiteSpace($pnpId)) {
        return $pnpId
    }
    try {
        $item = Get-CimInstance -Namespace 'root/StandardCimv2' -ClassName 'MSFT_NetAdapter' -Filter "InterfaceIndex=$([int]$Adapter.ifIndex)" -ErrorAction Stop | Select-Object -First 1
        return [string]$item.PnPDeviceID
    }
    catch {
        return ''
    }
}

function Get-AdapterDriverVersion {
    param([string]$PnpId)
    if ([string]::IsNullOrWhiteSpace($PnpId)) { return '' }
    try {
        $property = Get-PnpDeviceProperty -InstanceId $PnpId -KeyName 'DEVPKEY_Device_DriverVersion' -ErrorAction Stop
        if (-not [string]::IsNullOrWhiteSpace([string]$property.Data)) { return [string]$property.Data }
    }
    catch {
    }
    try {
        $matches = @(Get-CimInstance -ClassName Win32_PnPSignedDriver -ErrorAction Stop | Where-Object { [string]$_.DeviceID -ieq $PnpId })
        if ($matches.Count -eq 1 -and -not [string]::IsNullOrWhiteSpace([string]$matches[0].DriverVersion)) {
            return [string]$matches[0].DriverVersion
        }
    }
    catch {
    }
    return ''
}

function Assert-AdapterIdentity {
    param([string]$AdapterGuid, [string]$PnpId, [string]$DriverVersion)
    $parsed = [guid]::Empty
    if (-not [guid]::TryParse(([string]$AdapterGuid).Trim('{}'), [ref]$parsed)) { throw '无线网卡 GUID 无效' }
    if ([string]::IsNullOrWhiteSpace($PnpId) -or $PnpId.Length -gt 1024) { throw '无法确认无线网卡硬件身份' }
    $matches = @(Get-PhysicalWifiAdapters | Where-Object { ([string]$_.InterfaceGuid).Trim('{}') -ieq $parsed.ToString('D') })
    if ($matches.Count -ne 1) { throw '找不到唯一的目标无线网卡' }
    $adapter = $matches[0]
    $currentPnpId = Get-AdapterPnpId -Adapter $adapter
    if ([string]::IsNullOrWhiteSpace($currentPnpId) -or $currentPnpId -ine $PnpId) {
        throw '无线网卡硬件身份已变化'
    }
    if (-not [string]::IsNullOrWhiteSpace($DriverVersion)) {
        $currentDriverVersion = Get-AdapterDriverVersion -PnpId $currentPnpId
        if ([string]::IsNullOrWhiteSpace($currentDriverVersion) -or $currentDriverVersion -cne $DriverVersion) {
            throw '无线网卡驱动版本已变化'
        }
    }
    return $adapter
}

function Assert-ActiveWifiTarget {
    param([string]$AdapterGuid, [string]$PnpId, [string]$DriverVersion, [string]$ExpectedSsid)
    $adapter = Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion
    $current = Get-CurrentConnectedWifi
    if ($null -eq $current -or ([string]$current.Adapter.InterfaceGuid).Trim('{}') -ine ([string]$AdapterGuid).Trim('{}')) {
        throw '默认联网路径已不再是目标无线网卡'
    }
    if ([string]::IsNullOrWhiteSpace($ExpectedSsid) -or [string]$current.SSID -cne $ExpectedSsid) {
        throw 'WiFi 网络已发生变化'
    }
    return $adapter
}

function Get-InternetProfileContext {
    try {
        $null = [Windows.Networking.Connectivity.NetworkInformation, Windows, ContentType = WindowsRuntime]
        $profile = [Windows.Networking.Connectivity.NetworkInformation]::GetInternetConnectionProfile()
        if ($null -eq $profile -or $null -eq $profile.NetworkAdapter) { return $null }
        $parsed = [guid]::Empty
        if (-not [guid]::TryParse(([string]$profile.NetworkAdapter.NetworkAdapterId).Trim('{}'), [ref]$parsed)) { return $null }
        return [pscustomobject]@{ Profile = $profile; AdapterGuid = $parsed.ToString('D') }
    }
    catch {
        return $null
    }
}

function Get-WlanInterfacesText {
    return (& $netshPath wlan show interfaces 2>$null | Out-String)
}

function Get-WlanInterfaceBlock {
    param($Adapter)
    try {
        $guid = ([string]$Adapter.InterfaceGuid).Trim('{}')
        $parsed = [guid]::Empty
        if (-not [guid]::TryParse($guid, [ref]$parsed)) { return $null }
        $output = Get-WlanInterfacesText
        $matches = @([regex]::Matches($output, '(?im)^\s*GUID\s*:\s*\{?([0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12})\}?\s*$'))
        $targetIndex = -1
        for ($i = 0; $i -lt $matches.Count; $i++) {
            if ([string]$matches[$i].Groups[1].Value -ieq $parsed.ToString('D')) {
                if ($targetIndex -ne -1) { return $null }
                $targetIndex = $i
            }
        }
        if ($targetIndex -lt 0) { return $null }
        $start = $matches[$targetIndex].Index
        $end = if ($targetIndex + 1 -lt $matches.Count) { $matches[$targetIndex + 1].Index } else { $output.Length }
        return $output.Substring($start, $end - $start)
    }
    catch {
        return $null
    }
}

function Get-WifiSsid {
    param($Adapter)
    $block = Get-WlanInterfaceBlock -Adapter $Adapter
    if ([string]::IsNullOrWhiteSpace([string]$block)) { return $null }
    $matches = @([regex]::Matches($block, '(?im)^\s*SSID\s*:\s*(.*?)\s*$'))
    if ($matches.Count -ne 1) { return $null }
    $ssid = $matches[0].Groups[1].Value.Trim()
    if ([string]::IsNullOrWhiteSpace($ssid)) { return $null }
    return $ssid
}

function Get-CurrentConnectedWifi {
    $internet = Get-InternetProfileContext
    if ($null -eq $internet) { return $null }
    $matches = @(Get-PhysicalWifiAdapters | Where-Object {
        ([string]$_.InterfaceGuid).Trim('{}') -ieq [string]$internet.AdapterGuid
    })
    if ($matches.Count -ne 1) { return $null }
    $adapter = $matches[0]
    if ([int]$adapter.InterfaceAdminStatus -ne 1 -or [string]$adapter.Status -ne 'Up') { return $null }
    $ssid = Get-WifiSsid -Adapter $adapter
    if ([string]::IsNullOrWhiteSpace([string]$ssid)) { return $null }
    return [pscustomobject]@{ Adapter = $adapter; SSID = $ssid; Internet = $internet }
}

function Get-LinkSpeedMbps {
    param([int]$InterfaceIndex)
    try {
        $item = Get-CimInstance -Namespace 'root/StandardCimv2' -ClassName 'MSFT_NetAdapter' -Filter "InterfaceIndex=$InterfaceIndex" -ErrorAction Stop | Select-Object -First 1
        [double]$speed = [double]$item.ReceiveLinkSpeed
        if ($speed -le 0) {
            $speed = [double]$item.TransmitLinkSpeed
        }
        if ($speed -gt 0) {
            return [math]::Round($speed / 1000000, 2)
        }
    }
    catch {
    }
    return $null
}

function Get-CurrentWifiBand {
    param($Adapter)
    $block = Get-WlanInterfaceBlock -Adapter $Adapter
    if (-not [string]::IsNullOrWhiteSpace([string]$block)) {
        $matches = @([regex]::Matches($block, '(?im)^\s*(?:Band|频带|頻帶|频段|頻段)\s*:\s*(2[\.,]4|5|6)\s*GHz\s*$'))
        if ($matches.Count -eq 1) { return $matches[0].Groups[1].Value.Replace(',', '.') + 'GHz' }
    }
    return $null
}

function Test-ArrayEqual {
    param($Actual, $Expected)
    $a = @($Actual | ForEach-Object { [string]$_ })
    $b = @($Expected | ForEach-Object { [string]$_ })
    if ($a.Count -ne $b.Count) {
        return $false
    }
    for ($i = 0; $i -lt $a.Count; $i++) {
        if ($a[$i] -cne $b[$i]) {
            return $false
        }
    }
    return $true
}

function Get-BandPropertyRank {
    param($Property)
    $key = ([string]$Property.RegistryKeyword).TrimStart('*')
    $name = [string]$Property.DisplayName
    if ($key -match '^(?i:RoamingPreferredBandType|PreferredBand|PreferBand|BandPreference|PreferredFrequencyBand|RoamingPreferredBand)$') {
        return 300
    }
    if ($key -match '^(?i)(?:roaming)?(?:preferred|prefer|pref)(?:frequency)?band(?:type)?$') {
        return 250
    }
    if ($name -match '^(?i)\s*(?:preferred\s*(?:frequency\s*)?band|band\s*preference|首选(?:频带|频段|波段)|(?:频带|频段|波段)(?:首选|优先)|首選(?:頻帶|頻段|波段)|(?:頻帶|頻段|波段)(?:首選|優先))\s*$') {
        return 200
    }
    return 0
}

function Get-SafeFiveGHzChoice {
    param($Property)
    $display = @($Property.ValidDisplayValues)
    $registry = @($Property.ValidRegistryValues)
    if ($display.Count -eq 0 -or $display.Count -ne $registry.Count) {
        return $null
    }
    $choices = @()
    for ($i = 0; $i -lt $display.Count; $i++) {
        $text = [string]$display[$i]
        $value = [string]$registry[$i]
        if ([string]::IsNullOrWhiteSpace($text) -or [string]::IsNullOrWhiteSpace($value)) {
            continue
        }
        try { $normalized = $text.Normalize([Text.NormalizationForm]::FormKC) } catch { $normalized = $text }
        $normalized = $normalized -replace '^\s*\d+\s*[\.\):：、]\s*', ''
        $compact = ($normalized -replace '[\s‐‑‒–—−-]', '').ToLowerInvariant().Replace('．', '.').Replace('，', ',')
        $hasFive = $compact -match '(?<![\d\.,])5(?:[\.,](?:0|2))?(?:g(?:hz)?|ггц|吉赫兹|千兆赫兹|吉赫|千兆赫)(?!\d)'
        $hasTwo = $compact -match '(?<![\d\.,])2[\.,]4(?!\d)'
        $hasSix = $compact -match '(?<![\d\.,])6(?:[\.,]0)?(?:g(?:hz)?|ггц|吉赫兹|千兆赫兹|吉赫|千兆赫)(?!\d)'
        $only = $normalized -match '(?i)only|solely|exclusive(?:ly)?|\bnur\b|ausschlie(?:ß|ss)lich|uniquement|seulement|\bsolo\b|solamente|e[xs]clusivamente|\bapenas\b|\btylko\b|только|仅|僅|只'
        $combined = $normalized -match '(?i)\b(?:dual|tri)[-\s]*band\b|\b(?:and|or)\b|双频|雙頻|三频|三頻|和|及|与|與'
        if (-not $combined) {
            $combined = $compact -match '(?i)(?:2[\.,]4|5|6)(?:g(?:hz)?)?[/+&]|[/+&](?:2[\.,]4|5|6)(?:g(?:hz)?)?'
        }
        $semantic = $compact -replace '[\(\)\[\]\{\}:：;；,_-]', ''
        $fiveToken = '5(?:[\.,](?:0|2))?(?:g(?:hz)?|ггц|吉赫兹|千兆赫兹|吉赫|千兆赫)'
        $bandToken = '(?:frequencyband|band|频带|频段|波段|頻帶|頻段|波段)'
        $preferenceToken = '(?:prefer(?:red|ence)?|first|priority|bevorzug(?:en|t)|pr[ée]f[ée]r(?:er|é)?|preferir|preferido|preferire|preferito|首选|优先|首選|優先|선호)'
        $semanticAllowed = $semantic -match ('^(?:' + $fiveToken + '(?:' + $bandToken + ')?|' + $preferenceToken + '(?:' + $bandToken + ')?' + $fiveToken + '(?:' + $bandToken + ')?|' + $fiveToken + '(?:' + $bandToken + ')?' + $preferenceToken + '(?:' + $bandToken + ')?)$')
        if ($hasFive -and -not $hasTwo -and -not $hasSix -and -not $only -and -not $combined -and $semanticAllowed) {
            $choices += [pscustomobject]@{ Display = $text; Value = $value }
        }
    }
    if ($choices.Count -ne 1) {
        return $null
    }
    return $choices[0]
}

function Get-BandPlan {
    param($Adapter)
    $plan = [pscustomobject][ordered]@{
        Supported = $false
        ChangeNeeded = $false
        Verified = $false
        Error = ''
        RegistryKeyword = ''
        DisplayName = ''
        OldValue = @()
        NewValue = @()
    }
    try {
        $properties = @(Get-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape([string]$Adapter.Name)) -AllProperties -ErrorAction Stop)
        $candidates = @(
            foreach ($property in $properties) {
                $rank = Get-BandPropertyRank -Property $property
                if ($rank -le 0) { continue }
                $choice = Get-SafeFiveGHzChoice -Property $property
                if ($null -ne $choice) {
                    [pscustomobject]@{ Property = $property; Choice = $choice; Rank = $rank }
                }
            }
        )
        if ($candidates.Count -eq 0) {
            $plan.Error = '驱动未提供可安全识别的首选5GHz选项'
            return $plan
        }
        $sorted = @($candidates | Sort-Object -Property @{ Expression = 'Rank'; Descending = $true })
        $topRank = [int]$sorted[0].Rank
        if (@($sorted | Where-Object { [int]$_.Rank -eq $topRank }).Count -ne 1) {
            $plan.Error = '驱动存在多个同级首选频带选项，为避免误改已跳过'
            return $plan
        }
        $property = $sorted[0].Property
        $registryKeyword = [string]$property.RegistryKeyword
        if ([string]::IsNullOrWhiteSpace($registryKeyword) -or $registryKeyword.Length -gt 256) {
            $plan.Error = '首选频带属性缺少可安全恢复的驱动关键字'
            return $plan
        }
        $target = [string]$sorted[0].Choice.Value
        $old = @($property.RegistryValue | ForEach-Object { [string]$_ })
        $valid = @($property.ValidRegistryValues | ForEach-Object { [string]$_ })
        if ($old.Count -ne 1 -or [string]::IsNullOrWhiteSpace($old[0]) -or -not ($valid -ccontains $old[0])) {
            $plan.Error = '原始频带值为空或无法确认可逆，未进行修改'
            return $plan
        }
        $plan.Supported = $true
        $plan.RegistryKeyword = $registryKeyword
        $plan.DisplayName = [string]$property.DisplayName
        $plan.OldValue = [string[]]$old
        $plan.NewValue = [string[]]@($target)
        if (Test-ArrayEqual -Actual $old -Expected @($target)) {
            $plan.Verified = $true
            return $plan
        }
        $plan.ChangeNeeded = $true
        return $plan
    }
    catch {
        $plan.Error = [string]$_.Exception.Message
        return $plan
    }
}

function Get-ModernStandbyState {
    $buffer = [IntPtr]::Zero
    try {
        if ($null -eq $script:powerNativeType) {
            $powerLibrary = [IO.Path]::Combine([Environment]::SystemDirectory, 'powrprof.dll')
            if (-not [IO.File]::Exists($powerLibrary)) { throw '缺少 Windows 电源能力组件' }
            $assemblyName = [Reflection.AssemblyName]::new('Wifi5GSafeNative_' + [guid]::NewGuid().ToString('N'))
            $assembly = [AppDomain]::CurrentDomain.DefineDynamicAssembly($assemblyName, [Reflection.Emit.AssemblyBuilderAccess]::Run)
            $module = $assembly.DefineDynamicModule($assemblyName.Name)
            $typeBuilder = $module.DefineType('Wifi5GSafe.PowerNative', [Reflection.TypeAttributes]::Public -bor [Reflection.TypeAttributes]::Sealed -bor [Reflection.TypeAttributes]::Abstract)
            $attributes = [Reflection.MethodAttributes]::Public -bor [Reflection.MethodAttributes]::Static -bor [Reflection.MethodAttributes]::PinvokeImpl
            $nativeMethod = $typeBuilder.DefinePInvokeMethod('GetPwrCapabilities', $powerLibrary, $attributes, [Reflection.CallingConventions]::Standard, [byte], [Type[]]@([IntPtr]), [Runtime.InteropServices.CallingConvention]::Winapi, [Runtime.InteropServices.CharSet]::Auto)
            $nativeMethod.SetImplementationFlags($nativeMethod.GetMethodImplementationFlags() -bor [Reflection.MethodImplAttributes]::PreserveSig)
            $script:powerNativeType = $typeBuilder.CreateType()
        }
        $buffer = [Runtime.InteropServices.Marshal]::AllocHGlobal(128)
        $returnValue = [byte]$script:powerNativeType.GetMethod('GetPwrCapabilities').Invoke($null, [object[]]@($buffer))
        if ($returnValue -eq 0) { throw '无法读取系统电源能力' }
        $aoAc = [Runtime.InteropServices.Marshal]::ReadByte($buffer, 20)
        if ($aoAc -ne 0 -and $aoAc -ne 1) { throw '系统待机能力返回值无效' }
        return $aoAc -eq 1
    }
    catch {
        return $null
    }
    finally {
        if ($buffer -ne [IntPtr]::Zero) { [Runtime.InteropServices.Marshal]::FreeHGlobal($buffer) }
    }
}

function Get-PowerPlan {
    param($Adapter)
    $plan = [pscustomobject][ordered]@{
        Supported = $false
        ChangeNeeded = $false
        Verified = $false
        Error = ''
        Method = ''
        InstanceName = ''
        OldValue = $null
        NewValue = $null
    }
    try {
        $modernStandby = Get-ModernStandbyState
        if ($null -eq $modernStandby) {
            $plan.Error = '无法安全确认待机架构，为保护电池已跳过节能断电修改'
            return $plan
        }
        if ($modernStandby) {
            $plan.Error = '检测到 Modern Standby，按 Windows 安全建议跳过节能断电修改'
            return $plan
        }
        $pnpId = [string]$Adapter.PnPDeviceID
        if ([string]::IsNullOrWhiteSpace($pnpId)) {
            $netCim = Get-CimInstance -Namespace 'root/StandardCimv2' -ClassName 'MSFT_NetAdapter' -Filter "InterfaceIndex=$([int]$Adapter.ifIndex)" -ErrorAction Stop | Select-Object -First 1
            $pnpId = [string]$netCim.PnPDeviceID
        }
        if (-not [string]::IsNullOrWhiteSpace($pnpId)) {
            $pattern = '^' + [regex]::Escape($pnpId) + '(?:_\d+)?$'
            $matches = @(Get-CimInstance -Namespace 'root/wmi' -ClassName 'MSPower_DeviceEnable' -ErrorAction Stop | Where-Object { [string]$_.InstanceName -match $pattern })
            if ($matches.Count -eq 1) {
                $plan.Supported = $true
                $plan.Method = 'MSPower'
                $plan.InstanceName = [string]$matches[0].InstanceName
                $plan.OldValue = [bool]$matches[0].Enable
                $plan.NewValue = $false
                if ([bool]$matches[0].Enable) { $plan.ChangeNeeded = $true } else { $plan.Verified = $true }
                return $plan
            }
        }
    }
    catch {
    }
    $plan.Error = '驱动未提供可验证的节能断电开关'
    return $plan
}

function Set-BandFromPlan {
    param([string]$AdapterGuid, [string]$PnpId, [string]$DriverVersion, [string]$ExpectedSsid, $Plan)
    $adapter = Assert-ActiveWifiTarget -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion -ExpectedSsid $ExpectedSsid
    $properties = @(Get-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape([string]$adapter.Name)) -AllProperties -ErrorAction Stop | Where-Object {
        [string]$_.RegistryKeyword -ceq [string]$Plan.RegistryKeyword
    })
    if ($properties.Count -ne 1) { throw '首选频带属性已消失或不唯一' }
    $property = $properties[0]
    $old = [string[]]@($Plan.OldValue | ForEach-Object { [string]$_ })
    $target = [string[]]@($Plan.NewValue | ForEach-Object { [string]$_ })
    $safeChoice = Get-SafeFiveGHzChoice -Property $property
    if ((Get-BandPropertyRank -Property $property) -le 0 -or $null -eq $safeChoice -or $target.Count -ne 1 -or [string]$safeChoice.Value -cne $target[0]) {
        throw '首选5GHz目标已无法安全确认'
    }
    $valid = @($property.ValidRegistryValues | ForEach-Object { [string]$_ })
    if ($old.Count -ne 1 -or -not ($valid -ccontains $old[0]) -or -not ($valid -ccontains $target[0])) { throw '频带计划已失效' }
    if (-not (Test-ArrayEqual -Actual $property.RegistryValue -Expected $old)) { throw '频带当前值已变化，拒绝覆盖' }
    $property | Set-NetAdapterAdvancedProperty -RegistryValue ([string[]]@($Plan.NewValue)) -NoRestart -Confirm:$false -ErrorAction Stop | Out-Null
    $adapter = Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion
    $checks = @(Get-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape([string]$adapter.Name)) -AllProperties -ErrorAction Stop | Where-Object {
        [string]$_.RegistryKeyword -ceq [string]$Plan.RegistryKeyword
    })
    if ($checks.Count -ne 1 -or -not (Test-ArrayEqual -Actual $checks[0].RegistryValue -Expected $Plan.NewValue)) {
        throw '首选频带写入后未通过校验'
    }
}

function Set-PowerFromPlan {
    param([string]$AdapterGuid, [string]$PnpId, [string]$DriverVersion, [string]$ExpectedSsid, $Plan)
    $adapter = Assert-ActiveWifiTarget -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion -ExpectedSsid $ExpectedSsid
    if ([string]$Plan.Method -eq 'MSPower') {
        $instancePattern = '^' + [regex]::Escape($PnpId) + '(?:_\d+)?$'
        if ([string]$Plan.InstanceName -notmatch $instancePattern -or $Plan.OldValue -isnot [bool]) { throw '电源管理实例或原值无效' }
        $matches = @(Get-CimInstance -Namespace 'root/wmi' -ClassName 'MSPower_DeviceEnable' -ErrorAction Stop | Where-Object { [string]$_.InstanceName -ieq [string]$Plan.InstanceName })
        if ($matches.Count -ne 1) { throw '电源管理实例已变化' }
        if ([bool]$matches[0].Enable -ne [bool]$Plan.OldValue) { throw '电源选项当前值已变化，拒绝覆盖' }
        Set-CimInstance -InputObject $matches[0] -Property @{ Enable = $false } -ErrorAction Stop | Out-Null
        [void](Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion)
        $check = @(Get-CimInstance -Namespace 'root/wmi' -ClassName 'MSPower_DeviceEnable' -ErrorAction Stop | Where-Object { [string]$_.InstanceName -ieq [string]$Plan.InstanceName })
        if ($check.Count -ne 1 -or [bool]$check[0].Enable) { throw '电源选项写入后未通过校验' }
        return
    }
    throw '电源设置方法不受支持'
}

function Test-BandValue {
    param($Adapter, $Record, $Expected)
    try {
        $properties = @(Get-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape([string]$Adapter.Name)) -AllProperties -ErrorAction Stop | Where-Object {
            [string]$_.RegistryKeyword -ceq [string]$Record.RegistryKeyword
        })
        return $properties.Count -eq 1 -and (Test-ArrayEqual -Actual $properties[0].RegistryValue -Expected $Expected)
    }
    catch { return $false }
}

function Test-PowerValue {
    param($Adapter, $Record, $Expected)
    try {
        if ([string]$Record.Method -eq 'MSPower') {
            $check = @(Get-CimInstance -Namespace 'root/wmi' -ClassName 'MSPower_DeviceEnable' -ErrorAction Stop | Where-Object { [string]$_.InstanceName -ieq [string]$Record.InstanceName })
            return $check.Count -eq 1 -and [bool]$check[0].Enable -eq [bool]$Expected
        }
    }
    catch {
    }
    return $false
}

function Assert-SnapshotSchema {
    param($Snapshot, [string[]]$AllowedStates)
    if ($null -eq $Snapshot -or [int]$Snapshot.Schema -ne 2 -or [string]$Snapshot.ScriptVersion -cne $scriptVersion -or $AllowedStates -notcontains [string]$Snapshot.State) { throw '恢复快照格式、版本或状态无效' }
    $transactionId = [guid]::Empty
    $adapterGuid = [guid]::Empty
    if (-not [guid]::TryParse([string]$Snapshot.TransactionId, [ref]$transactionId) -or -not [guid]::TryParse(([string]$Snapshot.AdapterGuid).Trim('{}'), [ref]$adapterGuid)) { throw '恢复快照身份编号无效' }
    if ([string]::IsNullOrWhiteSpace([string]$Snapshot.AdapterPnpId) -or ([string]$Snapshot.AdapterPnpId).Length -gt 1024) { throw '恢复快照缺少硬件身份' }
    if ([string]::IsNullOrWhiteSpace([string]$Snapshot.DriverVersion) -or ([string]$Snapshot.DriverVersion).Length -gt 128) { throw '恢复快照缺少驱动版本' }
    if ($Snapshot.OriginalAdminUp -isnot [bool] -or $Snapshot.RestartAttempted -isnot [bool]) { throw '恢复快照状态字段无效' }
    if ([string]$Snapshot.State -in @('RestorePending', 'RestoreComplete')) {
        if ($null -eq $Snapshot.PSObject.Properties['RestoreAdapterWasUp'] -or $Snapshot.RestoreAdapterWasUp -isnot [bool]) { throw '恢复事务缺少网卡启用状态' }
    }
    $created = [DateTimeOffset]::MinValue
    if (-not [DateTimeOffset]::TryParse([string]$Snapshot.CreatedUtc, [ref]$created)) { throw '恢复快照时间无效' }
    if ($null -eq $Snapshot.Band -and $null -eq $Snapshot.Power) { throw '恢复快照没有设置记录' }
    if ($null -ne $Snapshot.Band) {
        $old = @($Snapshot.Band.OldValue | ForEach-Object { [string]$_ })
        $new = @($Snapshot.Band.NewValue | ForEach-Object { [string]$_ })
        if ([string]::IsNullOrWhiteSpace([string]$Snapshot.Band.RegistryKeyword) -or ([string]$Snapshot.Band.RegistryKeyword).Length -gt 256 -or $old.Count -ne 1 -or $new.Count -ne 1 -or [string]::IsNullOrWhiteSpace($old[0]) -or [string]::IsNullOrWhiteSpace($new[0]) -or $Snapshot.Band.ChangedByTransaction -isnot [bool] -or $Snapshot.Band.Attempted -isnot [bool]) { throw '频带恢复记录无效' }
    }
    if ($null -ne $Snapshot.Power) {
        if ([string]$Snapshot.Power.Method -ne 'MSPower' -or $Snapshot.Power.ChangedByTransaction -isnot [bool] -or $Snapshot.Power.Attempted -isnot [bool] -or [string]::IsNullOrWhiteSpace([string]$Snapshot.Power.InstanceName) -or $Snapshot.Power.OldValue -isnot [bool] -or $Snapshot.Power.NewValue -isnot [bool] -or [bool]$Snapshot.Power.NewValue) { throw '电源管理实例记录无效' }
    }
    $changed = ($null -ne $Snapshot.Band -and [bool]$Snapshot.Band.ChangedByTransaction) -or ($null -ne $Snapshot.Power -and [bool]$Snapshot.Power.ChangedByTransaction)
    if (-not $changed) { throw '恢复快照未记录任何事务变更' }
    if ($null -ne $Snapshot.Band -and [bool]$Snapshot.Band.Attempted -and -not [bool]$Snapshot.Band.ChangedByTransaction) { throw '频带事务阶段不一致' }
    if ($null -ne $Snapshot.Power -and [bool]$Snapshot.Power.Attempted -and -not [bool]$Snapshot.Power.ChangedByTransaction) { throw '电源事务阶段不一致' }
    if ([string]$Snapshot.State -in @('CommitReady', 'LastSuccess', 'RestorePending', 'RestoreComplete')) {
        if (-not [bool]$Snapshot.RestartAttempted -or ($null -ne $Snapshot.Band -and [bool]$Snapshot.Band.ChangedByTransaction -and -not [bool]$Snapshot.Band.Attempted) -or ($null -ne $Snapshot.Power -and [bool]$Snapshot.Power.ChangedByTransaction -and -not [bool]$Snapshot.Power.Attempted)) { throw '已提交事务的阶段记录不完整' }
    }
}

function Write-SnapshotAtomic {
    param(
        [string]$Path,
        $Snapshot,
        [ValidateSet('OptimizePending', 'CommitReady', 'LastSuccess', 'RestorePending', 'RestoreComplete')][string]$ExpectedState
    )
    if ([string]$Snapshot.State -cne $ExpectedState) { throw '待写入恢复快照的事务状态不一致' }
    Assert-SnapshotSchema -Snapshot $Snapshot -AllowedStates @($ExpectedState)
    Write-JsonAtomic -Path $Path -Value $Snapshot
}

function Restart-WifiSafely {
    param([string]$AdapterGuid, [string]$PnpId, [string]$DriverVersion, [bool]$EnsureEnabled = $true)
    $result = [pscustomobject]@{ Success = $false; Deferred = $false; Message = '' }
    try {
        $adapter = Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion
        if ([int]$adapter.InterfaceAdminStatus -ne 1) {
            if (-not $EnsureEnabled) {
                $result.Success = $true
                $result.Deferred = $true
                $result.Message = '无线网卡当前为禁用状态，设置会在下次启用或重启后生效'
                return $result
            }
            $adapter | Enable-NetAdapter -Confirm:$false -ErrorAction Stop | Out-Null
            Start-Sleep -Seconds 2
            $adapter = Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion
            if ([int]$adapter.InterfaceAdminStatus -ne 1) { throw '无线网卡未能恢复为启用状态' }
            $result.Success = $true
            $result.Message = '无线网卡已重新启用并载入设置'
            return $result
        }
        try {
            $adapter | Restart-NetAdapter -Confirm:$false -ErrorAction Stop | Out-Null
        }
        catch {
            $current = Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion
            if ($EnsureEnabled -and [int]$current.InterfaceAdminStatus -ne 1) {
                $current | Enable-NetAdapter -Confirm:$false -ErrorAction Stop | Out-Null
                Start-Sleep -Seconds 2
                $current = Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion
                if ([int]$current.InterfaceAdminStatus -eq 1) {
                    $result.Success = $true
                    $result.Message = '重启命令异常后已恢复启用并载入设置'
                    return $result
                }
            }
            if ([int]$current.InterfaceAdminStatus -eq 1) {
                $result.Success = $true
                $result.Deferred = $true
                $result.Message = '无线网卡保持启用，但系统未能即时重启；设置将在网卡下次重新启用或 Windows 重启后载入'
                return $result
            }
            throw
        }
        $result.Success = $true
        $result.Message = '无线网卡已重启'
        return $result
    }
    catch {
        $result.Message = [string]$_.Exception.Message
        return $result
    }
}

function Wait-AdapterAdminReady {
    param([string]$AdapterGuid, [string]$PnpId, [string]$DriverVersion, [int]$TimeoutSeconds = 60)
    $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSeconds)
    do {
        try {
            $adapter = Assert-AdapterIdentity -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion
            if ([int]$adapter.InterfaceAdminStatus -eq 1) { return $adapter }
        }
        catch {
        }
        if ([DateTime]::UtcNow -ge $deadline) { break }
        Start-Sleep -Seconds 1
    } while ($true)
    return $null
}

function Wait-OriginalWifiConnection {
    param([string]$AdapterGuid, [string]$PnpId, [string]$DriverVersion, [string]$ExpectedSsid, [int]$TimeoutSeconds = 90)
    $deadline = [DateTime]::UtcNow.AddSeconds($TimeoutSeconds)
    do {
        try {
            return Assert-ActiveWifiTarget -AdapterGuid $AdapterGuid -PnpId $PnpId -DriverVersion $DriverVersion -ExpectedSsid $ExpectedSsid
        }
        catch {
        }
        if ([DateTime]::UtcNow -ge $deadline) { break }
        Start-Sleep -Seconds 1
    } while ($true)
    return $null
}

function Restore-Snapshot {
    param($Snapshot, [ValidateSet('Rollback', 'UserRestore')][string]$Purpose)
    $result = [pscustomobject][ordered]@{ Success = $false; Changed = $false; RestartDeferred = $false; Message = ''; Adapter = $null }
    $errors = New-Object 'Collections.Generic.List[string]'
    try {
        $states = if ($Purpose -eq 'Rollback') { @('OptimizePending') } else { @('RestorePending') }
        Assert-SnapshotSchema -Snapshot $Snapshot -AllowedStates $states
        $guid = [string]$Snapshot.AdapterGuid
        $pnpId = [string]$Snapshot.AdapterPnpId
        $driverVersion = [string]$Snapshot.DriverVersion
        $adapter = Assert-AdapterIdentity -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion

        $bandRelevant = $null -ne $Snapshot.Band -and [bool]$Snapshot.Band.ChangedByTransaction -and [bool]$Snapshot.Band.Attempted
        $powerRelevant = $null -ne $Snapshot.Power -and [bool]$Snapshot.Power.ChangedByTransaction -and [bool]$Snapshot.Power.Attempted

        if ($bandRelevant) {
            try {
                $adapter = Assert-AdapterIdentity -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion
                $properties = @(Get-NetAdapterAdvancedProperty -Name ([WildcardPattern]::Escape([string]$adapter.Name)) -AllProperties -ErrorAction Stop | Where-Object { [string]$_.RegistryKeyword -ceq [string]$Snapshot.Band.RegistryKeyword })
                if ($properties.Count -ne 1) { throw '找不到唯一的频带恢复属性' }
                $property = $properties[0]
                $old = [string[]]@($Snapshot.Band.OldValue | ForEach-Object { [string]$_ })
                $new = [string[]]@($Snapshot.Band.NewValue | ForEach-Object { [string]$_ })
                $valid = @($property.ValidRegistryValues | ForEach-Object { [string]$_ })
                $choice = Get-SafeFiveGHzChoice -Property $property
                if ((Get-BandPropertyRank -Property $property) -le 0 -or $null -eq $choice -or [string]$choice.Value -cne $new[0] -or -not ($valid -ccontains $old[0]) -or -not ($valid -ccontains $new[0])) { throw '驱动频带枚举与恢复记录不再一致' }
                $current = [string[]]@($property.RegistryValue | ForEach-Object { [string]$_ })
                if (-not (Test-ArrayEqual -Actual $current -Expected $old)) {
                    $canRestore = [bool]$Snapshot.Band.ChangedByTransaction -and [bool]$Snapshot.Band.Attempted -and (Test-ArrayEqual -Actual $current -Expected $new)
                    if (-not $canRestore) { throw '频带值已被其他操作修改，拒绝覆盖' }
                    $property | Set-NetAdapterAdvancedProperty -RegistryValue $old -NoRestart -Confirm:$false -ErrorAction Stop | Out-Null
                    $result.Changed = $true
                }
                $adapter = Assert-AdapterIdentity -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion
                if (-not (Test-BandValue -Adapter $adapter -Record $Snapshot.Band -Expected $old)) { throw '频带原值恢复校验失败' }
            }
            catch {
                [void]$errors.Add('频带：' + [string]$_.Exception.Message)
            }
        }

        if ($powerRelevant) {
            try {
                $adapter = Assert-AdapterIdentity -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion
                $instancePattern = '^' + [regex]::Escape($pnpId) + '(?:_\d+)?$'
                if ([string]$Snapshot.Power.InstanceName -notmatch $instancePattern) { throw '电源实例不属于目标无线网卡' }
                $matches = @(Get-CimInstance -Namespace 'root/wmi' -ClassName 'MSPower_DeviceEnable' -ErrorAction Stop | Where-Object { [string]$_.InstanceName -ieq [string]$Snapshot.Power.InstanceName })
                if ($matches.Count -ne 1) { throw '找不到唯一的电源恢复实例' }
                $current = [bool]$matches[0].Enable
                $old = [bool]$Snapshot.Power.OldValue
                $new = [bool]$Snapshot.Power.NewValue
                if ($current -ne $old) {
                    $canRestore = [bool]$Snapshot.Power.ChangedByTransaction -and [bool]$Snapshot.Power.Attempted -and $current -eq $new
                    if (-not $canRestore) { throw '电源值已被其他操作修改，拒绝覆盖' }
                    Set-CimInstance -InputObject $matches[0] -Property @{ Enable = $old } -ErrorAction Stop | Out-Null
                    $result.Changed = $true
                }
                $adapter = Assert-AdapterIdentity -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion
                if (-not (Test-PowerValue -Adapter $adapter -Record $Snapshot.Power -Expected $Snapshot.Power.OldValue)) { throw '电源原值恢复校验失败' }
            }
            catch {
                [void]$errors.Add('电源：' + [string]$_.Exception.Message)
            }
        }

        $restartRequired = ($null -ne $Snapshot.Band -and [bool]$Snapshot.Band.Attempted) -or ($null -ne $Snapshot.Power -and [bool]$Snapshot.Power.Attempted) -or [bool]$Snapshot.RestartAttempted
        if ($restartRequired) {
            $ensureEnabled = if ($Purpose -eq 'UserRestore' -and $Snapshot.PSObject.Properties['RestoreAdapterWasUp']) { [bool]$Snapshot.RestoreAdapterWasUp } else { [bool]$Snapshot.OriginalAdminUp }
            $restart = Restart-WifiSafely -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion -EnsureEnabled $ensureEnabled
            if (-not $restart.Success) { [void]$errors.Add('重启：' + [string]$restart.Message) }
            elseif ($restart.Deferred) { $result.RestartDeferred = $true }
            elseif ($null -eq (Wait-AdapterAdminReady -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion -TimeoutSeconds 60)) { [void]$errors.Add('重启：无线网卡未恢复为启用状态') }
        }

        try {
            $adapter = Assert-AdapterIdentity -AdapterGuid $guid -PnpId $pnpId -DriverVersion $driverVersion
            if ($bandRelevant -and -not (Test-BandValue -Adapter $adapter -Record $Snapshot.Band -Expected ([string[]]@($Snapshot.Band.OldValue)))) { [void]$errors.Add('频带：重启后原值校验失败') }
            if ($powerRelevant -and -not (Test-PowerValue -Adapter $adapter -Record $Snapshot.Power -Expected $Snapshot.Power.OldValue)) { [void]$errors.Add('电源：重启后原值校验失败') }
            $result.Adapter = $adapter
        }
        catch {
            [void]$errors.Add('身份：' + [string]$_.Exception.Message)
        }
        if ($errors.Count -eq 0) {
            $result.Success = $true
            $result.Message = if ($result.RestartDeferred) { '原始设置值已恢复并校验；将在网卡下次重新启用或 Windows 重启后载入' } else { '原始设置已恢复、重载并校验' }
        }
        else {
            $result.Message = $errors -join '；'
        }
        return $result
    }
    catch {
        $result.Message = [string]$_.Exception.Message
        return $result
    }
}

function Get-SpeedPermission {
    param($Adapter)
    try {
        $internet = Get-InternetProfileContext
        if ($null -eq $internet) {
            return [pscustomobject]@{ Allowed = $false; Reason = '无法确认当前网络是否计费' }
        }
        $profile = $internet.Profile
        $profileGuid = [string]$internet.AdapterGuid
        $adapterGuid = ([string]$Adapter.InterfaceGuid).Trim('{}')
        if ($profileGuid -ine $adapterGuid) {
            return [pscustomobject]@{ Allowed = $false; Reason = '默认联网路径不是当前无线网卡' }
        }
        $cost = $profile.GetConnectionCost()
        $costType = [string]$cost.NetworkCostType
        if ($costType -eq 'Fixed' -or $costType -eq 'Variable') {
            return [pscustomobject]@{ Allowed = $false; Reason = '计费网络已跳过测速' }
        }
        if ([bool]$cost.Roaming) {
            return [pscustomobject]@{ Allowed = $false; Reason = '漫游网络已跳过测速' }
        }
        if ([bool]$cost.OverDataLimit -or [bool]$cost.ApproachingDataLimit) {
            return [pscustomobject]@{ Allowed = $false; Reason = '流量额度受限，已跳过测速' }
        }
        if ($null -ne $cost.PSObject.Properties['BackgroundDataUsageRestricted'] -and [bool]$cost.BackgroundDataUsageRestricted) {
            return [pscustomobject]@{ Allowed = $false; Reason = '后台流量受限，已跳过测速' }
        }
        if ($costType -ne 'Unrestricted') {
            return [pscustomobject]@{ Allowed = $false; Reason = '无法确认网络不限流量，已跳过测速' }
        }
        return [pscustomobject]@{ Allowed = $true; Reason = '' }
    }
    catch {
        return [pscustomobject]@{ Allowed = $false; Reason = '无法确认网络计费状态，已跳过测速' }
    }
}

function Get-RxBytes {
    param($Adapter)
    try {
        return [uint64](($Adapter | Get-NetAdapterStatistics -ErrorAction Stop).ReceivedBytes)
    }
    catch { return $null }
}

function Measure-WifiSpeed {
    param($Adapter, [string]$ExpectedSsid)
    $request = $null
    $response = $null
    $stream = $null
    try {
        $permission = Get-SpeedPermission -Adapter $Adapter
        if (-not $permission.Allowed) { throw ([string]$permission.Reason) }
        $before = Get-RxBytes -Adapter $Adapter
        if ($null -eq $before) { throw '无法读取无线网卡流量计数器' }
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
        [int64]$bytesWanted = 32MB
        $uri = [uri]('https://speed.cloudflare.com/__down?bytes=' + $bytesWanted + '&r=' + [guid]::NewGuid().ToString('N'))
        $request = [Net.HttpWebRequest][Net.WebRequest]::Create($uri)
        $request.Method = 'GET'
        $request.UserAgent = 'Windows-WiFi-Optimizer-Safe/4.1'
        $request.Timeout = 10000
        $request.ReadWriteTimeout = 5000
        $request.CachePolicy = New-Object Net.Cache.RequestCachePolicy([Net.Cache.RequestCacheLevel]::NoCacheNoStore)
        $response = [Net.HttpWebResponse]$request.GetResponse()
        $stream = $response.GetResponseStream()
        $buffer = New-Object byte[] 262144
        [int64]$received = 0
        $watch = [Diagnostics.Stopwatch]::StartNew()
        while ($received -lt $bytesWanted -and $watch.Elapsed.TotalSeconds -lt 8) {
            $read = $stream.Read($buffer, 0, [Math]::Min($buffer.Length, [int]($bytesWanted - $received)))
            if ($read -le 0) { break }
            $received += $read
        }
        $watch.Stop()
        if ($received -lt 1MB -or $watch.Elapsed.TotalSeconds -lt 0.1) { throw '测速样本不足' }
        Start-Sleep -Milliseconds 300
        $connection = Get-CurrentConnectedWifi
        if ($null -eq $connection -or ([string]$connection.Adapter.InterfaceGuid).Trim('{}') -ine ([string]$Adapter.InterfaceGuid).Trim('{}') -or [string]$connection.SSID -cne $ExpectedSsid) { throw '测速期间联网路径或SSID发生变化' }
        $current = $connection.Adapter
        $after = Get-RxBytes -Adapter $current
        if ($null -eq $after -or [uint64]$after -lt [uint64]$before -or ([uint64]$after - [uint64]$before) -lt [uint64]([double]$received * 0.6)) {
            throw '测速流量未确认经过当前无线网卡'
        }
        return [pscustomobject]@{ Mbps = [math]::Round(([double]$received * 8 / $watch.Elapsed.TotalSeconds / 1000000), 2); Error = '' }
    }
    catch {
        return [pscustomobject]@{ Mbps = $null; Error = [string]$_.Exception.Message }
    }
    finally {
        if ($null -ne $stream) { try { $stream.Dispose() } catch {} }
        if ($null -ne $response) { try { $response.Dispose() } catch {} }
        if ($null -ne $request) { try { $request.Abort() } catch {} }
    }
}

function Format-Speed {
    param($Value)
    if ($null -eq $Value) { return '未测得' }
    return ('{0:0.00} Mbps' -f [double]$Value)
}

function Format-BandPlan {
    param($Plan)
    if ($Plan.Verified -and -not $Plan.ChangeNeeded) { return '原本已首选5GHz' }
    if ($Plan.ChangeNeeded -and $Plan.Verified) { return '已首选5GHz并校验' }
    if (-not [string]::IsNullOrWhiteSpace([string]$Plan.Error)) { return '未修改：' + [string]$Plan.Error }
    return '未修改'
}

function Format-PowerPlan {
    param($Plan)
    if ($Plan.Verified -and -not $Plan.ChangeNeeded) { return '节能断电原本已关闭' }
    if ($Plan.ChangeNeeded -and $Plan.Verified) { return '已关闭节能断电并校验' }
    if (-not [string]::IsNullOrWhiteSpace([string]$Plan.Error)) { return '未修改：' + [string]$Plan.Error }
    return '未修改'
}

function Copy-PlainObject {
    param($Value)
    return (($Value | ConvertTo-Json -Depth 10 -Compress) | ConvertFrom-Json -ErrorAction Stop)
}

function Finalize-OptimizationCommit {
    param($Snapshot)
    Assert-SnapshotSchema -Snapshot $Snapshot -AllowedStates @('CommitReady')
    $lastSuccess = Copy-PlainObject -Value $Snapshot
    $lastSuccess.State = 'LastSuccess'
    Write-SnapshotAtomic -Path $successPath -Snapshot $lastSuccess -ExpectedState 'LastSuccess'
    Assert-DataFilePath -Path $pendingPath
    Remove-Item -LiteralPath $pendingPath -Force -ErrorAction Stop
}

function Finalize-UserRestore {
    param($Snapshot)
    if ([string]$Snapshot.State -eq 'RestorePending') {
        Assert-SnapshotSchema -Snapshot $Snapshot -AllowedStates @('RestorePending')
        $Snapshot.State = 'RestoreComplete'
        $Snapshot | Add-Member -NotePropertyName RestoredUtc -NotePropertyValue ([DateTime]::UtcNow.ToString('o')) -Force
        Write-SnapshotAtomic -Path $pendingPath -Snapshot $Snapshot -ExpectedState 'RestoreComplete'
    }
    Assert-SnapshotSchema -Snapshot $Snapshot -AllowedStates @('RestoreComplete')
    if (Test-Path -LiteralPath $successPath) {
        $lastSuccess = Read-JsonFile -Path $successPath
        Assert-SnapshotSchema -Snapshot $lastSuccess -AllowedStates @('LastSuccess')
        if ([string]$lastSuccess.TransactionId -ine [string]$Snapshot.TransactionId) { throw '成功记录与恢复事务不一致' }
        Remove-Item -LiteralPath $successPath -Force -ErrorAction Stop
    }
    Remove-Item -LiteralPath $pendingPath -Force -ErrorAction Stop
}

function Resolve-PendingTransaction {
    param($Pending)
    $state = [string]$Pending.State
    if ($state -eq 'OptimizePending') {
        $restore = Restore-Snapshot -Snapshot $Pending -Purpose Rollback
        if (-not $restore.Success) { throw ('自动回滚未完成：' + $restore.Message) }
        Remove-Item -LiteralPath $pendingPath -Force -ErrorAction Stop
        return [pscustomobject]@{ Title = '已完成安全恢复'; Text = '检测到上次操作未正常结束。' + $restore.Message + '；本次不会继续优化。' }
    }
    if ($state -eq 'CommitReady') {
        $stillVerified = $false
        try {
            $adapter = Assert-AdapterIdentity -AdapterGuid ([string]$Pending.AdapterGuid) -PnpId ([string]$Pending.AdapterPnpId) -DriverVersion ([string]$Pending.DriverVersion)
            $bandOk = $null -eq $Pending.Band -or (Test-BandValue -Adapter $adapter -Record $Pending.Band -Expected ([string[]]@($Pending.Band.NewValue)))
            $powerOk = $null -eq $Pending.Power -or (Test-PowerValue -Adapter $adapter -Record $Pending.Power -Expected $Pending.Power.NewValue)
            $stillVerified = $bandOk -and $powerOk
        }
        catch {
        }
        Finalize-OptimizationCommit -Snapshot $Pending
        $text = if ($stillVerified) { '检测到上次优化已通过校验但记录尚未收尾，现已再次确认设置并完成记录。本次不会重复修改。' } else { '检测到上次已提交的优化记录尚未收尾，现已完成记录；当前设备值无法再次确认，因此没有覆盖当前设置。' }
        return [pscustomobject]@{ Title = '已完成上次优化'; Text = $text }
    }
    if ($state -eq 'RestorePending') {
        $restore = Restore-Snapshot -Snapshot $Pending -Purpose UserRestore
        if (-not $restore.Success) { throw ('恢复事务未完成：' + $restore.Message) }
        Finalize-UserRestore -Snapshot $Pending
        return [pscustomobject]@{ Title = 'WiFi 设置恢复完成'; Text = $restore.Message + '，恢复记录已安全消费。' }
    }
    if ($state -eq 'RestoreComplete') {
        Finalize-UserRestore -Snapshot $Pending
        return [pscustomobject]@{ Title = 'WiFi 设置恢复完成'; Text = '检测到上次恢复已完成但记录尚未收尾，现已安全完成清理。' }
    }
    throw '未完成事务状态无效，未执行任何设备写入'
}

$mutex = $null
$mutexOwned = $false
try {
    $mutex = New-Object Threading.Mutex($false, 'Global\WiFi5GOptimizer_SAFE_6D4C2A91')
    try {
        $mutexOwned = $mutex.WaitOne(0, $false)
    }
    catch [Threading.AbandonedMutexException] {
        $mutexOwned = $true
    }
    if (-not $mutexOwned) {
        Show-Popup -Text '优化程序已经在运行，请等待当前任务完成。' -Title '5GHz WiFi 安全优化' -Icon 48
        exit 3
    }

    Initialize-DataDirectory

    if (Test-Path -LiteralPath $pendingPath) {
        Write-Host '检测到上次未完成事务，正在优先安全处理...' -ForegroundColor Yellow
        try {
            $pending = Read-JsonFile -Path $pendingPath
            $resolved = Resolve-PendingTransaction -Pending $pending
            Write-Log -Text $resolved.Text
            Show-Popup -Text $resolved.Text -Title $resolved.Title -Icon 64
            exit 0
        }
        catch {
            $text = '检测到未完成事务，但安全处理未成功：' + [string]$_.Exception.Message + [Environment]::NewLine + '事务记录已保留；请重启电脑后再次双击恢复脚本。'
            Write-Log -Text $text
            Show-Popup -Text $text -Title '需要再次恢复' -Icon 16
            exit 4
        }
    }

    if ($mode -ieq '--restore') {
        if (-not (Test-Path -LiteralPath $successPath)) {
            $text = '没有找到可恢复的最近成功优化记录，电脑设置未被修改。'
            Write-Log -Text $text
            Show-Popup -Text $text -Title '无需恢复' -Icon 48
            exit 0
        }
        $lastSuccess = Read-JsonFile -Path $successPath
        Assert-SnapshotSchema -Snapshot $lastSuccess -AllowedStates @('LastSuccess')
        $restoreSnapshot = Copy-PlainObject -Value $lastSuccess
        $restoreSnapshot.State = 'RestorePending'
        $restoreSnapshot | Add-Member -NotePropertyName RestoreRequestedUtc -NotePropertyValue ([DateTime]::UtcNow.ToString('o')) -Force
        $restoreAdapter = Assert-AdapterIdentity -AdapterGuid ([string]$restoreSnapshot.AdapterGuid) -PnpId ([string]$restoreSnapshot.AdapterPnpId) -DriverVersion ([string]$restoreSnapshot.DriverVersion)
        $restoreSnapshot | Add-Member -NotePropertyName RestoreAdapterWasUp -NotePropertyValue ([bool]([int]$restoreAdapter.InterfaceAdminStatus -eq 1)) -Force
        Write-SnapshotAtomic -Path $pendingPath -Snapshot $restoreSnapshot -ExpectedState 'RestorePending'
        $restore = Restore-Snapshot -Snapshot $restoreSnapshot -Purpose UserRestore
        if ($restore.Success) {
            Finalize-UserRestore -Snapshot $restoreSnapshot
            $text = $restore.Message + [Environment]::NewLine + '最近一次恢复记录已消费，不会在以后重复覆盖设置。'
            Write-Log -Text $text
            Show-Popup -Text $text -Title 'WiFi 设置恢复完成' -Icon 64
            exit 0
        }
        $text = '恢复未完全成功：' + $restore.Message + [Environment]::NewLine + '请重启电脑后再次运行一键恢复脚本。'
        Write-Log -Text $text
        Show-Popup -Text $text -Title 'WiFi 设置恢复未完成' -Icon 16
        exit 5
    }

    Write-Host '正在安全检测当前连接的无线网卡...' -ForegroundColor Cyan
    $current = Get-CurrentConnectedWifi
    if ($null -eq $current) {
        $text = '无法确认 Windows 当前首选联网路径是一张已连接的物理无线网卡。' + [Environment]::NewLine + '请先连接目标WiFi，并暂时断开VPN或有线网络后再运行；电脑设置未被修改。'
        Write-Log -Text $text
        Show-Popup -Text $text -Title '未执行优化' -Icon 48
        exit 2
    }
    $adapter = $current.Adapter
    $ssidBefore = [string]$current.SSID
    $guid = ([string]$adapter.InterfaceGuid).Trim('{}')
    $adapterPnpId = Get-AdapterPnpId -Adapter $adapter
    $driverVersion = Get-AdapterDriverVersion -PnpId $adapterPnpId
    $bandBefore = Get-CurrentWifiBand -Adapter $adapter
    $linkBefore = Get-LinkSpeedMbps -InterfaceIndex ([int]$adapter.ifIndex)
    $bandPlan = Get-BandPlan -Adapter $adapter
    $powerPlan = Get-PowerPlan -Adapter $adapter

    $bandRecord = $null
    if ($bandPlan.Supported) {
        $bandRecord = [pscustomobject][ordered]@{
            RegistryKeyword = [string]$bandPlan.RegistryKeyword
            DisplayName = [string]$bandPlan.DisplayName
            OldValue = [string[]]@($bandPlan.OldValue)
            NewValue = [string[]]@($bandPlan.NewValue)
            ChangedByTransaction = [bool]$bandPlan.ChangeNeeded
            Attempted = $false
        }
    }
    $powerRecord = $null
    if ($powerPlan.Supported) {
        $powerRecord = [pscustomobject][ordered]@{
            Method = [string]$powerPlan.Method
            InstanceName = [string]$powerPlan.InstanceName
            OldValue = $powerPlan.OldValue
            NewValue = $powerPlan.NewValue
            ChangedByTransaction = [bool]$powerPlan.ChangeNeeded
            Attempted = $false
        }
    }
    $hasChanges = [bool]$bandPlan.ChangeNeeded -or [bool]$powerPlan.ChangeNeeded
    if ($hasChanges -and ([string]::IsNullOrWhiteSpace($adapterPnpId) -or [string]::IsNullOrWhiteSpace($driverVersion))) {
        throw '无法同时确认无线网卡 PnP 身份和驱动版本，已拒绝修改'
    }

    $speedPermission = [pscustomobject]@{ Allowed = $false; Reason = '未发生安全变更，已跳过测速' }
    $beforeProbe = [pscustomobject]@{ Mbps = $null; Error = [string]$speedPermission.Reason }
    if ($hasChanges) {
        $speedPermission = Get-SpeedPermission -Adapter $adapter
        $beforeProbe.Error = [string]$speedPermission.Reason
        if ($speedPermission.Allowed) {
            Write-Host '正在进行优化前短时测速...' -ForegroundColor Cyan
            $beforeProbe = Measure-WifiSpeed -Adapter $adapter -ExpectedSsid $ssidBefore
        }
    }

    $snapshot = [pscustomobject][ordered]@{
        Schema = 2
        ScriptVersion = $scriptVersion
        TransactionId = [guid]::NewGuid().ToString('D')
        State = 'OptimizePending'
        CreatedUtc = [DateTime]::UtcNow.ToString('o')
        AdapterGuid = $guid
        AdapterPnpId = $adapterPnpId
        DriverVersion = $driverVersion
        AdapterName = [string]$adapter.Name
        AdapterDescription = [string]$adapter.InterfaceDescription
        OriginalAdminUp = [bool]([int]$adapter.InterfaceAdminStatus -eq 1)
        RestartAttempted = $false
        Band = $bandRecord
        Power = $powerRecord
    }
    if ($hasChanges) {
        Write-Host '正在创建安全恢复点...' -ForegroundColor Cyan
        Write-SnapshotAtomic -Path $pendingPath -Snapshot $snapshot -ExpectedState 'OptimizePending'
        if ($bandPlan.ChangeNeeded) {
            $snapshot.Band.Attempted = $true
            Write-SnapshotAtomic -Path $pendingPath -Snapshot $snapshot -ExpectedState 'OptimizePending'
            Set-BandFromPlan -AdapterGuid $guid -PnpId $adapterPnpId -DriverVersion $driverVersion -ExpectedSsid $ssidBefore -Plan $bandPlan
        }
        if ($powerPlan.ChangeNeeded) {
            $snapshot.Power.Attempted = $true
            Write-SnapshotAtomic -Path $pendingPath -Snapshot $snapshot -ExpectedState 'OptimizePending'
            Set-PowerFromPlan -AdapterGuid $guid -PnpId $adapterPnpId -DriverVersion $driverVersion -ExpectedSsid $ssidBefore -Plan $powerPlan
        }
        Write-Host '正在安全重启无线网卡并校验...' -ForegroundColor Cyan
        $snapshot.RestartAttempted = $true
        Write-SnapshotAtomic -Path $pendingPath -Snapshot $snapshot -ExpectedState 'OptimizePending'
        $restart = Restart-WifiSafely -AdapterGuid $guid -PnpId $adapterPnpId -DriverVersion $driverVersion -EnsureEnabled $true
        if (-not $restart.Success -or $restart.Deferred) { throw ('无线网卡重启未成功：' + $restart.Message) }
        $adapter = Wait-OriginalWifiConnection -AdapterGuid $guid -PnpId $adapterPnpId -DriverVersion $driverVersion -ExpectedSsid $ssidBefore -TimeoutSeconds 90
        if ($null -eq $adapter) { throw '原 WiFi 或默认联网路径未在限定时间内恢复' }
        if ($null -ne $bandRecord -and -not (Test-BandValue -Adapter $adapter -Record $bandRecord -Expected $bandRecord.NewValue)) { throw '重启后首选5GHz设置未通过校验' }
        if ($null -ne $powerRecord -and -not (Test-PowerValue -Adapter $adapter -Record $powerRecord -Expected $powerRecord.NewValue)) { throw '重启后电源设置未通过校验' }
        $bandPlan.Verified = $null -ne $bandRecord
        $powerPlan.Verified = $null -ne $powerRecord
        $snapshot.State = 'CommitReady'
        $snapshot | Add-Member -NotePropertyName CompletedUtc -NotePropertyValue ([DateTime]::UtcNow.ToString('o')) -Force
        Write-SnapshotAtomic -Path $pendingPath -Snapshot $snapshot -ExpectedState 'CommitReady'
        Finalize-OptimizationCommit -Snapshot $snapshot
    }

    $adapterAfter = Get-AdapterByGuid -InterfaceGuid $guid
    $ssidAfter = $null
    $bandAfter = $null
    $linkAfter = $null
    $currentAfter = Get-CurrentConnectedWifi
    $samePath = $null -ne $currentAfter -and ([string]$currentAfter.Adapter.InterfaceGuid).Trim('{}') -ieq $guid
    if ($samePath) {
        $adapterAfter = $currentAfter.Adapter
        $ssidAfter = Get-WifiSsid -Adapter $adapterAfter
        $bandAfter = Get-CurrentWifiBand -Adapter $adapterAfter
        $linkAfter = Get-LinkSpeedMbps -InterfaceIndex ([int]$adapterAfter.ifIndex)
    }
    $afterProbe = [pscustomobject]@{ Mbps = $null; Error = '未测速' }
    $sameSsid = $samePath -and -not [string]::IsNullOrWhiteSpace($ssidBefore) -and $ssidBefore -ceq [string]$ssidAfter
    if ($hasChanges -and $speedPermission.Allowed -and $sameSsid -and $null -ne $adapterAfter) {
        Write-Host '正在进行优化后短时测速...' -ForegroundColor Cyan
        $afterPermission = Get-SpeedPermission -Adapter $adapterAfter
        if ($afterPermission.Allowed) {
            $afterProbe = Measure-WifiSpeed -Adapter $adapterAfter -ExpectedSsid $ssidBefore
        }
        else {
            $afterProbe.Error = [string]$afterPermission.Reason
        }
    }
    elseif ($hasChanges -and -not $sameSsid) {
        $afterProbe.Error = '优化后联网路径或SSID已变化，不进行误导性对比'
    }
    else {
        $afterProbe.Error = [string]$speedPermission.Reason
    }

    $compare = '未比较'
    if ($sameSsid -and $null -ne $beforeProbe.Mbps -and $null -ne $afterProbe.Mbps -and [double]$beforeProbe.Mbps -gt 0) {
        $percent = (([double]$afterProbe.Mbps - [double]$beforeProbe.Mbps) / [double]$beforeProbe.Mbps) * 100
        $compare = ('{0:+0.0;-0.0;0.0}%' -f $percent)
    }
    $beforeBandText = if ([string]::IsNullOrWhiteSpace([string]$bandBefore)) { '未识别' } else { [string]$bandBefore }
    $afterBandText = if ($hasChanges -and -not $sameSsid) { '不可比' } elseif ([string]::IsNullOrWhiteSpace([string]$bandAfter)) { '未识别' } else { [string]$bandAfter }
    $afterLinkText = if ($hasChanges -and -not $sameSsid) { '不可比' } else { Format-Speed -Value $linkAfter }
    $beforeSpeedText = Format-Speed -Value $beforeProbe.Mbps
    if ($null -eq $beforeProbe.Mbps -and -not [string]::IsNullOrWhiteSpace([string]$beforeProbe.Error)) { $beforeSpeedText += '（' + [string]$beforeProbe.Error + '）' }
    $afterSpeedText = Format-Speed -Value $afterProbe.Mbps
    if ($null -eq $afterProbe.Mbps -and -not [string]::IsNullOrWhiteSpace([string]$afterProbe.Error)) { $afterSpeedText += '（' + [string]$afterProbe.Error + '）' }
    $bandPlan.Verified = $bandPlan.Verified -or (-not $bandPlan.ChangeNeeded -and $bandPlan.Supported)
    $powerPlan.Verified = $powerPlan.Verified -or (-not $powerPlan.ChangeNeeded -and $powerPlan.Supported)
    $recoveryText = if ($hasChanges) { $successPath } else { '未创建（电脑设置没有变化）' }
    $message = @"
已安全处理当前连接的无线网卡：$([string]$adapter.Name)
WiFi：$ssidBefore

首选频带：$(Format-BandPlan -Plan $bandPlan)
节能设置：$(Format-PowerPlan -Plan $powerPlan)

当前频段：$beforeBandText → $afterBandText
链路速率：$(Format-Speed -Value $linkBefore) → $afterLinkText
短时下载：$beforeSpeedText → $afterSpeedText
同一SSID测速变化：$compare

安全恢复记录：$recoveryText
提示：5GHz是驱动连接偏好，不保证热点可用、实际频段或千兆宽带一定跑满；短时下载仅供本次前后参考。
"@
    $title = if ($hasChanges -and $bandPlan.Supported -and $bandPlan.Verified) { '5GHz WiFi 安全优化完成' } elseif ($hasChanges) { 'WiFi 电源优化完成（频带未修改）' } elseif ($bandPlan.Verified -and $powerPlan.Verified) { 'WiFi 已处于目标设置' } else { 'WiFi 检查完成（未进行不确定修改）' }
    Write-Log -Text $message
    Show-Popup -Text $message -Title $title -Icon 64
}
catch {
    $cause = [string]$_.Exception.Message
    $rollbackText = ''
    if ($script:storageReady -and (Test-Path -LiteralPath $pendingPath)) {
        try {
            $pending = Read-JsonFile -Path $pendingPath
            $resolved = Resolve-PendingTransaction -Pending $pending
            $rollbackText = [Environment]::NewLine + $resolved.Text
        }
        catch {
            $rollbackText = [Environment]::NewLine + '自动安全处理未完成：' + [string]$_.Exception.Message + [Environment]::NewLine + '事务记录已保留，请重启后再次运行恢复脚本。'
        }
    }
    $text = '执行失败：' + $cause + $rollbackText
    Write-Log -Text $text
    Show-Popup -Text $text -Title '5GHz WiFi 安全优化未完成' -Icon 16
    exit 1
}
finally {
    if ($null -ne $mutex) {
        if ($mutexOwned) { try { $mutex.ReleaseMutex() } catch {} }
        try { $mutex.Dispose() } catch {}
    }
}
