[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$workflowDirectory = Join-Path $repositoryRoot '.github\workflows'
$workflowPath = Join-Path $repositoryRoot '.github\workflows\ci.yml'
$harnessPath = Join-Path $PSScriptRoot 'Test-Release.ps1'
$publisherPath = Join-Path $repositoryRoot 'tools\Publish-Release.ps1'

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

$workflow = [IO.File]::ReadAllText($workflowPath)
$harness = [IO.File]::ReadAllText($harnessPath)
$publisher = [IO.File]::ReadAllText($publisherPath)
$workflowFiles = @(Get-ChildItem -LiteralPath $workflowDirectory -File | Where-Object { $_.Extension -in @('.yml', '.yaml') })

Assert-True ($workflowFiles.Count -eq 1 -and $workflowFiles[0].FullName -ceq $workflowPath) 'Only the read-only CI workflow may exist in the repository.'
Assert-True ($workflow -notmatch '(?im)^\s*pull_request_target\s*:') 'CI must never use pull_request_target.'
Assert-True ($workflow -match '(?ms)^permissions:\s*\r?\n\s+contents:\s*read\s*$') 'CI permissions must be read-only.'
Assert-True ($workflow -notmatch '(?im)^\s*contents:\s*write\s*$') 'No repository workflow may receive contents: write.'
Assert-True ($workflow -match 'actions/checkout@[0-9a-f]{40}') 'Checkout must be pinned to a full commit SHA.'
Assert-True ($workflow -match 'persist-credentials:\s*false') 'Checkout credentials must not persist.'
Assert-True ($workflow -notmatch '(?i)dist[/\\].*\.bat|runas|Start-Process|Invoke-WebRequest|curl(?:\.exe)?|Measure-WifiSpeed') 'CI workflow contains a forbidden execution or network path.'
Assert-True ($workflow -notmatch '(?i)ReadOnly-WifiCompatibility|ReadOnly-ModernStandby') 'Manual hardware probes must not run in hosted CI.'

Assert-True ($publisher.Contains("`$canonicalOrigin = 'https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer.git'") -and $publisher.Contains('if ($originUrl -cne $canonicalOrigin)') -and $publisher -notmatch '\$originUrl\s+-[^\r\n]*match') 'Publisher must require the exact canonical GitHub origin URL.'
$nativeInvokerMatch = [regex]::Match($publisher, "(?s)(?<definition>function Invoke-NativeChecked \{.*?\r?\n\})\r?\n\r?\nfunction Get-NativeText")
Assert-True $nativeInvokerMatch.Success 'Publisher native invocation function could not be isolated for testing.'
Invoke-Expression $nativeInvokerMatch.Groups['definition'].Value
$nativeFixture = Join-Path $repositoryRoot 'tests\fixtures\native_stderr_fixture.bat'
$preferenceBeforeFixture = $ErrorActionPreference
$nativeSuccess = Invoke-NativeChecked -FilePath $nativeFixture -Arguments @('0')
Assert-True ($nativeSuccess.ExitCode -eq 0 -and $nativeSuccess.Output.Contains('NATIVE_STDOUT') -and $nativeSuccess.Output.Contains('NATIVE_STDERR')) 'Publisher must capture successful native stdout and stderr without terminating.'
Assert-True ($ErrorActionPreference -ceq $preferenceBeforeFixture) 'Publisher native invocation must restore the caller error preference.'
$nativeAllowedFailure = Invoke-NativeChecked -FilePath $nativeFixture -Arguments @('9') -AllowFailure
Assert-True ($nativeAllowedFailure.ExitCode -eq 9 -and $nativeAllowedFailure.Output.Contains('NATIVE_STDERR')) 'Publisher must return an explicitly allowed native failure and its stderr.'
$nativeFailureStopped = $false
try { [void](Invoke-NativeChecked -FilePath $nativeFixture -Arguments @('7')) }
catch { $nativeFailureStopped = $_.Exception.Message.Contains('exit code 7') }
Assert-True $nativeFailureStopped 'Publisher must stop on a nonzero native exit code unless failure is explicitly allowed.'
Assert-True ($publisher -match "'GH_HOST'.+'GH_TOKEN'.+'GITHUB_TOKEN'.+'GH_ENTERPRISE_TOKEN'.+'GH_CONFIG_DIR'" -and $publisher -match "'api', '--hostname', 'github\.com', 'user'" -and $publisher -match "authenticatedLogin -cne 'LeiQingliang'" -and $publisher -match "qualifiedRepository = 'github\.com/'") 'Publisher must reject GitHub CLI environment overrides and pin the host and account.'
Assert-True ($publisher -match 'origin/main' -and $publisher -match 'refs/tags/' -and $publisher -match "cat-file.+-t") 'Publisher must bind an annotated tag to origin/main.'
Assert-True ($publisher -match 'git/ref/tags/' -and $publisher -match 'git/tags/' -and $publisher -match 'githubTagObject\.object\.sha -cne \$head') 'Publisher must independently verify the annotated tag target through the GitHub API.'
Assert-True ($publisher -match 'immutable-releases' -and $publisher -match "'release', 'verify'" -and $publisher -match "'release', 'verify-asset'" -and $publisher -match 'isImmutable') 'Publisher must require and verify a GitHub immutable Release attestation.'
Assert-True ($publisher -match 'System32\\WindowsPowerShell' -and $publisher -match 'Sysnative\\WindowsPowerShell' -and $publisher -match 'SysWOW64\\WindowsPowerShell') 'Publisher must rerun the gate with native x64 and x86 Windows PowerShell 5.1.'
Assert-True ($publisher -match 'IsWow64Process2' -and $publisher -match 'nativeArchitecture -ne 0x8664') 'Publisher must use the native Windows machine architecture and reject a release host other than AMD64.'
$nativeProbeMatch = [regex]::Match($publisher, "(?s)Add-Type -Language CSharp -ErrorAction Stop -TypeDefinition @'\r?\n(?<source>.*?)\r?\n'@")
Assert-True $nativeProbeMatch.Success 'Publisher native-architecture probe source could not be isolated for testing.'
if ($null -eq ('WiFi5G.Release.NativeArchitectureProbe' -as [type])) {
    Add-Type -Language CSharp -ErrorAction Stop -TypeDefinition $nativeProbeMatch.Groups['source'].Value
}
Assert-True ([WiFi5G.Release.NativeArchitectureProbe]::GetNativeMachine() -eq 0x8664) 'Native architecture probe must report AMD64 on the supported release test host, including from the x86 process.'
Assert-True ($publisher -match 'release-manifest\.json' -and $publisher -match "'VERSION'") 'Publisher must bind the tag to VERSION and the release manifest.'
$draftIndex = $publisher.IndexOf("@('release', 'create'", [StringComparison]::Ordinal)
$uploadIndex = $publisher.IndexOf("@('release', 'upload'", [StringComparison]::Ordinal)
$downloadIndex = $publisher.IndexOf("@('release', 'download'", [StringComparison]::Ordinal)
$publishIndex = $publisher.IndexOf("'--draft=false'", [StringComparison]::Ordinal)
Assert-True ($draftIndex -ge 0 -and $uploadIndex -gt $draftIndex -and $downloadIndex -gt $uploadIndex -and $publishIndex -gt $downloadIndex) 'Publisher must create a draft, upload, download-verify and only then publish.'
Assert-True ($publisher -match 'RELEASE-ASSETS-SHA256\.txt' -and $publisher -match 'Get-FileHash') 'Publisher must verify the release asset set and hashes.'

$expectedTests = @(
    'CiSafetyGate.ps1',
    'OfflineExecutionSafety.QA.ps1',
    'RepositoryQuality.QA.ps1',
    'PairIntegrity.QA.ps1',
    'Adversarial.QA.ps1',
    'EnvironmentHardening.QA.ps1',
    'RunnerIntegrity.QA.ps1',
    '..\tools\Test-ReleasePackage.ps1',
    '..\tools\Test-ReproducibleBuild.ps1'
)
foreach ($test in $expectedTests) {
    Assert-True ($harness.IndexOf("'" + $test + "'", [StringComparison]::OrdinalIgnoreCase) -ge 0) ('Release harness omits: ' + $test)
}
$harnessReferences = @([regex]::Matches($harness, "'([^'\r\n]+\.ps1)'") | ForEach-Object { $_.Groups[1].Value })
Assert-True ($harnessReferences.Count -eq $expectedTests.Count) 'Release harness contains an unreviewed or duplicate PowerShell entrypoint.'
foreach ($reference in $harnessReferences) {
    Assert-True ($expectedTests -contains $reference) ('Release harness contains an unreviewed PowerShell entrypoint: ' + $reference)
}
Assert-True ($harness -notmatch '(?i)ReadOnly-WifiCompatibility|ReadOnly-ModernStandby|\.bat[''"]') 'Release harness contains a hardware probe or BAT execution.'

'CI_SAFETY_GATE_OK'
