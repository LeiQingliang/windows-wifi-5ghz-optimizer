param([string]$BatPath = (Join-Path $PSScriptRoot '..\..\dist\WiFi_5GHz_OneClick_Optimizer.bat'))
$ErrorActionPreference = 'Stop'
$path = [IO.Path]::GetFullPath($BatPath)
$raw = [IO.File]::ReadAllText($path)
$marker = ':__WIFI5G_SAFE_PS_6D4C2A91__'
$payload = $raw.Substring($raw.LastIndexOf($marker) + $marker.Length).TrimStart("`r", "`n")
$definitions = $payload.Substring(0, $payload.IndexOf('$mutex = $null'))
Invoke-Expression $definitions
$current = Get-CurrentConnectedWifi
if ($null -eq $current) {
    'NO_UNIQUE_DEFAULT_WIFI'
    exit 0
}
$adapter = $current.Adapter
$pnpId = Get-AdapterPnpId -Adapter $adapter
$driver = Get-AdapterDriverVersion -PnpId $pnpId
$band = Get-BandPlan -Adapter $adapter
$modernStandby = Get-ModernStandbyState
$power = Get-PowerPlan -Adapter $adapter
$cost = Get-SpeedPermission -Adapter $adapter
[pscustomobject]@{
    Name = $adapter.Name
    Guid = $adapter.InterfaceGuid
    SSID = $current.SSID
    PnpPresent = -not [string]::IsNullOrWhiteSpace($pnpId)
    DriverVersion = $driver
    BandSupported = $band.Supported
    BandChange = $band.ChangeNeeded
    BandOld = $band.OldValue -join ','
    BandNew = $band.NewValue -join ','
    ModernStandby = $modernStandby
    PowerSupported = $power.Supported
    PowerChange = $power.ChangeNeeded
    SpeedAllowed = $cost.Allowed
    SpeedReason = $cost.Reason
} | Format-List
