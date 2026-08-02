param([string]$BatPath = (Join-Path $PSScriptRoot '..\dist\WiFi_5GHz_OneClick_Optimizer.bat'))
$ErrorActionPreference = 'Stop'
$path = [IO.Path]::GetFullPath($BatPath)
$raw = [IO.File]::ReadAllText($path)
$marker = ':__WIFI5G_SAFE_PS_6D4C2A91__'
$markerMatches = [regex]::Matches($raw, '(?m)^' + [regex]::Escape($marker) + '\r?$')
if ($markerMatches.Count -ne 1) { throw 'payload marker count failed' }
$payload = $raw.Substring($markerMatches[0].Index + $markerMatches[0].Length).TrimStart("`r", "`n")
$tokens = $null
$errors = $null
[void][Management.Automation.Language.Parser]::ParseInput($payload, [ref]$tokens, [ref]$errors)
if ($errors.Count -ne 0) { throw ('payload AST: ' + $errors[0].Message) }
$runnerMatch = [regex]::Match($raw, '(?m)^set "RUNNER_TEMPLATE_B64=([A-Za-z0-9+/=]+)"\r?$')
if (-not $runnerMatch.Success) { throw 'runner template missing' }
$runner = [Text.Encoding]::Unicode.GetString([Convert]::FromBase64String($runnerMatch.Groups[1].Value))
$runnerTokens = $null
$runnerErrors = $null
[void][Management.Automation.Language.Parser]::ParseInput($runner, [ref]$runnerTokens, [ref]$runnerErrors)
if ($runnerErrors.Count -ne 0) { throw ('runner AST: ' + $runnerErrors[0].Message) }
$outerLine = @($raw -split '\r?\n' | Where-Object { $_ -like '"%PS_EXE%"*' })
if ($outerLine.Count -ne 1) { throw 'outer launcher line missing' }
$outerCode = $outerLine[0].Substring($outerLine[0].IndexOf('-Command "') + 10).TrimEnd('"')
$outerTokens = $null
$outerErrors = $null
[void][Management.Automation.Language.Parser]::ParseInput($outerCode, [ref]$outerTokens, [ref]$outerErrors)
if ($outerErrors.Count -ne 0) { throw ('outer launcher AST: ' + $outerErrors[0].Message) }
$preamble = $raw.Substring(0, $markerMatches[0].Index)
$firstPowerShell = $preamble.IndexOf('"%PS_EXE%"', [StringComparison]::Ordinal)
if ($firstPowerShell -lt 0) { throw 'first PowerShell launch missing' }
$definitions = $payload.Substring(0, $payload.IndexOf('$mutex = $null'))

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function New-BandProperty([string]$Current = '0', [string]$FiveText = 'Prefer 5 GHz') {
    return [pscustomobject]@{
        RegistryKeyword = '*PreferredBand'
        DisplayName = 'Preferred Band'
        RegistryValue = [string[]]@($Current)
        ValidDisplayValues = @('No Preference', $FiveText, 'Other')
        ValidRegistryValues = [string[]]@('0', '2', '3')
    }
}

function New-Snapshot([string]$State = 'OptimizePending', [bool]$WithPower = $false) {
    $snapshot = [pscustomobject][ordered]@{
        Schema = 2
        ScriptVersion = '4.1'
        TransactionId = '11111111-1111-1111-1111-111111111111'
        State = $State
        CreatedUtc = [DateTime]::UtcNow.ToString('o')
        AdapterGuid = '22222222-2222-2222-2222-222222222222'
        AdapterPnpId = 'PCI\VEN_QA'
        DriverVersion = '1.2.3.4'
        AdapterName = 'Wi-Fi QA'
        AdapterDescription = 'QA Adapter'
        OriginalAdminUp = $true
        RestartAttempted = $true
        Band = [pscustomobject][ordered]@{
            RegistryKeyword = '*PreferredBand'
            DisplayName = 'Preferred Band'
            OldValue = [string[]]@('0')
            NewValue = [string[]]@('2')
            ChangedByTransaction = $true
            Attempted = $true
        }
        Power = $null
    }
    if ($WithPower) {
        $snapshot.Power = [pscustomobject][ordered]@{
            Method = 'MSPower'
            InstanceName = 'PCI\VEN_QA'
            OldValue = $true
            NewValue = $false
            ChangedByTransaction = $true
            Attempted = $true
        }
    }
    if ($State -in @('RestorePending', 'RestoreComplete')) {
        $snapshot | Add-Member -NotePropertyName RestoreAdapterWasUp -NotePropertyValue $true -Force
    }
    return $snapshot
}

& {
    Invoke-Expression $definitions
    $base = New-BandProperty
    Assert-True ($null -ne (Get-SafeFiveGHzChoice -Property $base)) 'valid 5 GHz preference rejected'
    foreach ($onlyText in @('5GOnly', 'Nur 5 GHz', '5 GHz uniquement', '5 GHz exclusivamente', '仅 5 GHz')) {
        $property = New-BandProperty -FiveText $onlyText
        Assert-True ($null -eq (Get-SafeFiveGHzChoice -Property $property)) ('exclusive value accepted: ' + $onlyText)
    }
    $numbered = New-BandProperty -FiveText '6. Prefer 5 GHz'
    Assert-True ($null -ne (Get-SafeFiveGHzChoice -Property $numbered)) 'numbered 5 GHz preference rejected as 6 GHz'
    $german = New-BandProperty -FiveText '5-GHz-Band bevorzugen'
    Assert-True ($null -ne (Get-SafeFiveGHzChoice -Property $german)) 'safe localized 5 GHz preference rejected'
}

& {
    Invoke-Expression $definitions
    $script:setCalls = 0
    $adapter = [pscustomobject]@{ Name = 'Wi-Fi QA'; InterfaceGuid = '{22222222-2222-2222-2222-222222222222}'; InterfaceAdminStatus = 1; Status = 'Up' }
    $script:power = [pscustomobject]@{ InstanceName = 'PCI\VEN_QA'; Enable = $true }
    function Assert-AdapterIdentity { return $adapter }
    function Get-NetAdapterAdvancedProperty { throw 'unchanged band must not be inspected during rollback' }
    function Set-NetAdapterAdvancedProperty { $script:setCalls++ }
    function Get-CimInstance { return $script:power }
    function Restart-WifiSafely { return [pscustomobject]@{ Success = $true; Deferred = $false; Message = '' } }
    function Wait-AdapterAdminReady { return $adapter }
    $snapshot = New-Snapshot -State OptimizePending -WithPower $true
    $snapshot.Band.ChangedByTransaction = $false
    $snapshot.Band.Attempted = $false
    $result = Restore-Snapshot -Snapshot $snapshot -Purpose Rollback
    Assert-True ($result.Success -and $script:setCalls -eq 0) 'rollback inspected or overwrote an unchanged band record'
}

& {
    Invoke-Expression $definitions
    function Get-WlanInterfacesText {
        return @"
    GUID : aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa
    SSID : FIRST
    Band : 2.4 GHz
    GUID : bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb
    SSID : SECOND
    Band : 5 GHz
"@
    }
    $adapter = [pscustomobject]@{ InterfaceGuid = '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}' }
    Assert-True ((Get-WifiSsid -Adapter $adapter) -ceq 'SECOND') 'multi-WLAN SSID mapped to first block'
    Assert-True ((Get-CurrentWifiBand -Adapter $adapter) -ceq '5GHz') 'multi-WLAN band mapped to first block'
}

& {
    Invoke-Expression $definitions
    $a1 = [pscustomobject]@{ InterfaceGuid = '{AAAAAAAA-AAAA-AAAA-AAAA-AAAAAAAAAAAA}'; InterfaceAdminStatus = 1; Status = 'Up' }
    $a2 = [pscustomobject]@{ InterfaceGuid = '{BBBBBBBB-BBBB-BBBB-BBBB-BBBBBBBBBBBB}'; InterfaceAdminStatus = 1; Status = 'Up' }
    function Get-PhysicalWifiAdapters { return @($a1, $a2) }
    function Get-WifiSsid($Adapter) { if ($Adapter.InterfaceGuid -eq $a2.InterfaceGuid) { return 'TARGET' }; return 'OTHER' }
    function Get-InternetProfileContext { return [pscustomobject]@{ AdapterGuid = 'bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb'; Profile = $null } }
    $selected = Get-CurrentConnectedWifi
    Assert-True ($null -ne $selected -and $selected.Adapter.InterfaceGuid -eq $a2.InterfaceGuid) 'default profile did not select exact WLAN GUID'
    function Get-InternetProfileContext { return [pscustomobject]@{ AdapterGuid = 'cccccccc-cccc-cccc-cccc-cccccccccccc'; Profile = $null } }
    Assert-True ($null -eq (Get-CurrentConnectedWifi)) 'Ethernet or VPN default path did not fail closed'
}

& {
    Invoke-Expression $definitions
    $script:setCalls = 0
    $adapter = [pscustomobject]@{ Name = 'Wi-Fi QA'; InterfaceGuid = '{22222222-2222-2222-2222-222222222222}' }
    $property = New-BandProperty -Current '3'
    function Assert-ActiveWifiTarget { return $adapter }
    function Assert-AdapterIdentity { return $adapter }
    function Get-NetAdapterAdvancedProperty { return $property }
    function Set-NetAdapterAdvancedProperty { $script:setCalls++ }
    $plan = [pscustomobject]@{ RegistryKeyword = '*PreferredBand'; OldValue = [string[]]@('0'); NewValue = [string[]]@('2') }
    $threw = $false
    try { Set-BandFromPlan -AdapterGuid '22222222-2222-2222-2222-222222222222' -PnpId 'PCI\VEN_QA' -DriverVersion '1.2.3.4' -ExpectedSsid 'QA' -Plan $plan } catch { $threw = $true }
    Assert-True ($threw -and $script:setCalls -eq 0) 'TOCTOU band value was overwritten'
}

& {
    Invoke-Expression $definitions
    $script:setCalls = 0
    $script:restartCalls = 0
    $adapter = [pscustomobject]@{ Name = 'Wi-Fi QA'; InterfaceGuid = '{22222222-2222-2222-2222-222222222222}'; InterfaceAdminStatus = 1; Status = 'Up' }
    $property = New-BandProperty -Current '3'
    function Assert-AdapterIdentity { return $adapter }
    function Get-NetAdapterAdvancedProperty { return $property }
    function Set-NetAdapterAdvancedProperty { $script:setCalls++ }
    function Restart-WifiSafely { $script:restartCalls++; return [pscustomobject]@{ Success = $true; Deferred = $false; Message = '' } }
    function Wait-AdapterAdminReady { return $adapter }
    $snapshot = New-Snapshot -State RestorePending
    $result = Restore-Snapshot -Snapshot $snapshot -Purpose UserRestore
    Assert-True (-not $result.Success -and $script:setCalls -eq 0) 'manual restore overwrote a third-party band value'
}

& {
    Invoke-Expression $definitions
    $script:restartCalls = 0
    $adapter = [pscustomobject]@{ Name = 'Wi-Fi QA'; InterfaceGuid = '{22222222-2222-2222-2222-222222222222}'; InterfaceAdminStatus = 1; Status = 'Up' }
    $property = New-BandProperty -Current '0'
    function Assert-AdapterIdentity { return $adapter }
    function Get-NetAdapterAdvancedProperty { return $property }
    function Restart-WifiSafely { $script:restartCalls++; return [pscustomobject]@{ Success = $true; Deferred = $false; Message = '' } }
    function Wait-AdapterAdminReady { return $adapter }
    $snapshot = New-Snapshot -State OptimizePending
    $snapshot.RestartAttempted = $false
    $result = Restore-Snapshot -Snapshot $snapshot -Purpose Rollback
    Assert-True ($result.Success -and $script:restartCalls -eq 1) 'retry skipped required adapter restart when values were already old'
}

& {
    Invoke-Expression $definitions
    $script:powerSetCalls = 0
    $adapter = [pscustomobject]@{ Name = 'Wi-Fi QA'; InterfaceGuid = '{22222222-2222-2222-2222-222222222222}'; InterfaceAdminStatus = 1; Status = 'Up' }
    $script:power = [pscustomobject]@{ InstanceName = 'PCI\VEN_QA'; Enable = $false }
    function Assert-AdapterIdentity { return $adapter }
    function Get-NetAdapterAdvancedProperty { throw 'band missing' }
    function Get-CimInstance { return $script:power }
    function Set-CimInstance { param($InputObject, $Property); $script:powerSetCalls++; $script:power.Enable = [bool]$Property.Enable }
    function Restart-WifiSafely { return [pscustomobject]@{ Success = $true; Deferred = $false; Message = '' } }
    function Wait-AdapterAdminReady { return $adapter }
    $snapshot = New-Snapshot -State OptimizePending -WithPower $true
    $result = Restore-Snapshot -Snapshot $snapshot -Purpose Rollback
    Assert-True ($script:powerSetCalls -eq 1 -and -not $result.Success) 'band failure prevented independent power restoration'
}

& {
    Invoke-Expression $definitions
    $snapshot = New-Snapshot -State OptimizePending
    $snapshot.AdapterPnpId = ''
    $threw = $false
    try { Assert-SnapshotSchema -Snapshot $snapshot -AllowedStates @('OptimizePending') } catch { $threw = $true }
    Assert-True $threw 'blank PnP identity accepted'
}

Assert-True ($raw -notmatch '(?i)Disable-NetAdapter|PnPCapabilities|Set-ItemProperty|\breg\.exe\b|netsh\.exe"\s+wlan\s+show\s+interfaces\s+name') 'unsafe or obsolete mutation path remains'
Assert-True ($raw -notmatch '(?i)\bInvoke-Expression\b|\biex\b') 'dynamic expression execution remains in release BAT'
Assert-True ($raw -match 'WiFi5GOptimizerSafeV41' -and $raw -match 'SetAccessRuleProtection\(\$true, \$false\)') 'protected state storage missing'
Assert-True ($raw -match "State = 'OptimizePending'" -and $raw -match "State = 'CommitReady'" -and $raw -match "State = 'RestorePending'") 'transaction phases missing'
Assert-True ($raw -match '\$snapshot\.RestartAttempted = \$true' -and $raw -match 'Wait-OriginalWifiConnection') 'restart or same-network commit gate missing'
Assert-True ($raw -match '\$hasChanges -and \$speedPermission\.Allowed' -and $raw -match '\[int64\]\$bytesWanted = 32MB') 'bounded conditional speed test missing'
Assert-True ($raw -notmatch 'OriginalSSID') 'SSID is still persisted in snapshot'
Assert-True ($raw -match 'PAIR_EXPECTED_SHA256' -and $raw -notmatch '\[Environmen\]') 'paired restore binding or runner spelling check failed'
Assert-True ($payload.StartsWith("`$PSModuleAutoLoadingPreference = 'None'") -and $payload -match 'Microsoft\.PowerShell\.Core\\Import-Module' -and $payload -match '\$PSHOME' -and $payload -match '\[Environment\]::SystemDirectory') 'trusted module or system executable pinning missing'
Assert-True ($runner.StartsWith("`$PSModuleAutoLoadingPreference='None'") -and $runner -match '\$env:PSModulePath=\[IO\.Path\]::Combine\(\$PSHOME,''Modules''\)' -and $outerCode -match '\$env:PSModulePath=\[IO\.Path\]::Combine\(\$PSHOME,''Modules''\)' -and $runner -notmatch '(?i)\bNew-Object\b|\bStart-Process\b' -and $outerCode -notmatch '(?i)\bNew-Object\b|\bStart-Process\b' -and $outerCode -match 'ProcessStartInfo' -and $outerCode -match '\[Environment\]::SystemDirectory') 'launcher still permits pre-integrity module autoload or Sysnative reuse'
foreach ($environmentName in @('COR_ENABLE_PROFILING', 'COR_PROFILER_PATH_64', 'APPDOMAIN_MANAGER_ASM', 'APPDOMAIN_MANAGER_CONFIG_FILE', 'COMPLUS_VERSION', 'COMPLUS_AltJitName', 'COMPLUS_GCName', 'CORECLR_ENABLE_PROFILING', 'DOTNET_STARTUP_HOOKS', 'DOTNET_DiagnosticPorts', 'PSModulePath', 'PSExecutionPolicyPreference')) {
    $clearText = 'set "' + $environmentName + '="'
    $clearIndex = $preamble.IndexOf($clearText, [StringComparison]::OrdinalIgnoreCase)
    Assert-True ($clearIndex -ge 0 -and $clearIndex -lt $firstPowerShell) ('pre-CLR environment clear missing: ' + $environmentName)
}
Assert-True ($preamble -match 'set COR_ >nul 2>&1\s*\r?\nif not errorlevel 1 exit /b 1' -and $preamble -match 'set COMPLUS_ >nul 2>&1\s*\r?\nif not errorlevel 1 exit /b 1' -and $preamble -match 'set APPDOMAIN_ >nul 2>&1\s*\r?\nif not errorlevel 1 exit /b 1') 'unknown CLR environment prefix is not fail-closed before first PowerShell'
Assert-True ($preamble -notmatch '%~[1-9]|%[1-9]|%\*' -and $preamble -notmatch '(?im)^\s*(?:if|for).*%~1') 'untrusted external BAT argument expansion remains before integrity validation'
Assert-True ($preamble -match 'for %%I in \("%CMD_APPDIR%\.\."\) do set "SystemRoot=%%~fI"' -and $preamble -match 'set "ComSpec=%CMD_APPDIR%cmd\.exe"' -and $preamble -match 'set "PATH=%CMD_APPDIR%;') 'first-stage trusted Windows environment reconstruction missing'
Assert-True ($outerCode -match '\$psi\.FileName=\$nativeCmd' -and $outerCode -notmatch '\$psi\.FileName=\$nativePs' -and $outerCode -match '\$psi\.Arguments=''/d /e:on /v:off /s /c ''' -and $outerCode -match 'set COMPLUS_ >nul 2>&1&&\(exit /b 92\)' -and $outerCode -match '''SystemRoot=''\+\$windowsDirectory' -and $outerCode -match '''ComSpec=''\+\$nativeCmd' -and $outerCode -match '''PSModulePath=''\+\[IO\.Path\]::Combine\(\$PSHOME,''Modules''\)') 'elevated native-cmd scrub or trusted environment reconstruction missing'
Assert-True ($raw -notmatch '(?i)GetTypeFromProgID|ComObject|WScript\.Shell') 'elevated per-user COM activation remains'
Assert-True ($raw -match '\$powerLibrary\s*=\s*\[IO\.Path\]::Combine\(\[Environment\]::SystemDirectory,\s*''powrprof\.dll''\)' -and $raw -match 'DefinePInvokeMethod\(''GetPwrCapabilities'',\s*\$powerLibrary' -and $raw -match 'ReadByte\(\$buffer, 20\)' -and $raw -match 'Modern Standby' -and $raw -notmatch 'Add-Type\s+-TypeDefinition|csc\.exe') 'Modern Standby safety gate missing, DLL path is not pinned, or disk compilation is used'
Assert-True ($raw -match 'catch \[Threading\.AbandonedMutexException\]' -and $raw -notmatch 'Local\\WiFi5GOptimizer') 'global mutex fail-closed handling missing'
Assert-True ($raw -match 'function Write-SnapshotAtomic' -and $raw -match 'Write-SnapshotAtomic -Path \$pendingPath -Snapshot \$snapshot -ExpectedState ''OptimizePending''') 'pre-write snapshot validation missing'

'FINAL_ADVERSARIAL_QA_OK'
