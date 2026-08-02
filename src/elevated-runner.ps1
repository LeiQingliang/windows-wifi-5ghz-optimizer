$PSModuleAutoLoadingPreference='None'
$env:PSModulePath=[IO.Path]::Combine($PSHOME,'Modules')
$ErrorActionPreference='Stop'
function Show-RunnerError([string]$Text){try{$null=[Reflection.Assembly]::Load('PresentationFramework, Version=4.0.0.0, Culture=neutral, PublicKeyToken=31bf3856ad364e35');[void][System.Windows.MessageBox]::Show($Text,'5GHz WiFi 安全优化',[System.Windows.MessageBoxButton]::OK,[System.Windows.MessageBoxImage]::Error)}catch{}}
try{
    $path=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('__PATH_B64__'))
    $env:BAT_MODE=[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('__MODE_B64__'))
    $expected='__EXPECTED_SHA256__'
    if([string]::IsNullOrWhiteSpace($path)-or $expected -notmatch '^[0-9A-F]{64}$'){throw '启动参数无效'}
    $bytes=[IO.File]::ReadAllBytes($path)
    $sha=[Security.Cryptography.SHA256]::Create()
    try{$actual=[BitConverter]::ToString($sha.ComputeHash($bytes)).Replace('-','')}finally{$sha.Dispose()}
    if($actual -cne $expected){throw '管理员确认期间脚本文件发生变化，已拒绝执行'}
    $text=[Text.UTF8Encoding]::new($false,$true).GetString($bytes)
    $markers=[regex]::Matches($text,'(?m)^:__WIFI5G_SAFE_PS_6D4C2A91__\r?$')
    if($markers.Count -ne 1){throw '脚本载荷标记无效'}
    $payload=$text.Substring($markers[0].Index+$markers[0].Length).TrimStart("`r","`n")
    & ([ScriptBlock]::Create($payload))
}
catch{
    Show-RunnerError ('脚本完整性检查失败，电脑设置未被修改。'+[Environment]::NewLine+[string]$_.Exception.Message)
    exit 9
}
