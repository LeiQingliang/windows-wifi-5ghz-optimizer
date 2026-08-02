[CmdletBinding()]
param(
    [string]$Tag,
    [string]$Repository = 'LeiQingliang/windows-wifi-5ghz-optimizer'
)

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$qualifiedRepository = 'github.com/' + $Repository

function Invoke-NativeChecked {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [Parameter(Mandatory = $true)][string[]]$Arguments,
        [switch]$AllowFailure
    )
    $previousErrorPreference = $ErrorActionPreference
    try {
        $ErrorActionPreference = 'Continue'
        $lines = @(& $FilePath @Arguments 2>&1 | ForEach-Object { [string]$_ })
        $exitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousErrorPreference
    }
    $result = [pscustomobject]@{ ExitCode = $exitCode; Output = ($lines -join "`n") }
    if (-not $AllowFailure -and $exitCode -ne 0) {
        $safeMessage = if ($lines.Count -gt 0) { $lines -join "`n" } else { 'No diagnostic output.' }
        throw ([IO.Path]::GetFileName($FilePath) + ' failed with exit code ' + $exitCode + ":`n" + $safeMessage)
    }
    return ,$result
}

function Get-NativeText {
    param([string]$FilePath, [string[]]$Arguments)
    return (Invoke-NativeChecked -FilePath $FilePath -Arguments $Arguments).Output.Trim()
}

function Assert-CleanDirectory {
    param([string]$Path)
    $items = @(Get-ChildItem -LiteralPath $Path -Force -ErrorAction Stop)
    if ($items.Count -ne 0) { throw ('Verification directory is not empty: ' + $Path) }
}

function Normalize-ReleaseBody {
    param([string]$Value)
    if ($null -eq $Value) { return '' }
    return $Value.Replace("`r`n", "`n").Replace("`r", "`n").TrimEnd("`n")
}

function Get-NativeProcessorArchitecture {
    if ($null -eq ('WiFi5G.Release.NativeArchitectureProbe' -as [type])) {
        Add-Type -Language CSharp -ErrorAction Stop -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

namespace WiFi5G.Release
{
    public static class NativeArchitectureProbe
    {
        [DllImport("kernel32.dll")]
        private static extern IntPtr GetCurrentProcess();

        [DllImport("kernel32.dll", SetLastError = true)]
        private static extern bool IsWow64Process2(IntPtr process, out ushort processMachine, out ushort nativeMachine);

        public static ushort GetNativeMachine()
        {
            ushort processMachine;
            ushort nativeMachine;
            if (!IsWow64Process2(GetCurrentProcess(), out processMachine, out nativeMachine))
            {
                throw new InvalidOperationException("IsWow64Process2 failed with Win32 error " + Marshal.GetLastWin32Error() + ".");
            }
            return nativeMachine;
        }
    }
}
'@
    }
    return [int][WiFi5G.Release.NativeArchitectureProbe]::GetNativeMachine()
}

$gitCommand = Get-Command git.exe -ErrorAction Stop
$ghCommand = Get-Command gh.exe -ErrorAction SilentlyContinue
if ($null -eq $ghCommand) {
    $installedGh = Join-Path $env:ProgramFiles 'GitHub CLI\gh.exe'
    if (Test-Path -LiteralPath $installedGh -PathType Leaf) { $ghCommand = Get-Item -LiteralPath $installedGh }
}
if ($null -eq $ghCommand) { throw 'GitHub CLI (gh.exe) is required.' }
$git = $gitCommand.Source
$gh = if ($ghCommand -is [Management.Automation.ApplicationInfo]) { $ghCommand.Source } else { $ghCommand.FullName }

foreach ($name in @('GH_HOST', 'GH_TOKEN', 'GITHUB_TOKEN', 'GH_ENTERPRISE_TOKEN', 'GH_CONFIG_DIR')) {
    if (-not [string]::IsNullOrWhiteSpace([Environment]::GetEnvironmentVariable($name))) { throw ('GitHub CLI environment override must be removed before publishing: ' + $name) }
}

$version = [IO.File]::ReadAllText((Join-Path $repositoryRoot 'VERSION')).Trim()
$manifest = Get-Content -LiteralPath (Join-Path $repositoryRoot 'dist\release-manifest.json') -Raw | ConvertFrom-Json
if ($version -notmatch '^\d+\.\d+\.\d+$' -or $version -cne [string]$manifest.version) { throw 'VERSION and release manifest do not contain the same semantic version.' }
$expectedTag = 'v' + $version
if ([string]::IsNullOrWhiteSpace($Tag)) { $Tag = $expectedTag }
if ($Tag -cne $expectedTag) { throw ('Tag must exactly match VERSION and release manifest: ' + $expectedTag) }
if ($Repository -cne 'LeiQingliang/windows-wifi-5ghz-optimizer') { throw 'Publishing to an unexpected repository is refused.' }

[void](Invoke-NativeChecked -FilePath $gh -Arguments @('auth', 'status', '--hostname', 'github.com'))
$authenticatedLogin = Get-NativeText -FilePath $gh -Arguments @('api', '--hostname', 'github.com', 'user', '--jq', '.login')
if ($authenticatedLogin -cne 'LeiQingliang') { throw 'GitHub CLI must be authenticated as LeiQingliang.' }
$remoteRepository = Get-NativeText -FilePath $gh -Arguments @('repo', 'view', $qualifiedRepository, '--json', 'nameWithOwner', '--jq', '.nameWithOwner')
if ($remoteRepository -cne $Repository) { throw 'The authenticated GitHub repository identity did not match.' }
[void](Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'verify', '--help'))
[void](Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'verify-asset', '--help'))
$immutableSettings = (Get-NativeText -FilePath $gh -Arguments @('api', '--hostname', 'github.com', '-H', 'X-GitHub-Api-Version: 2026-03-10', ('repos/' + $Repository + '/immutable-releases'))) | ConvertFrom-Json
if (-not [bool]$immutableSettings.enabled) { throw 'GitHub immutable releases must be enabled before publishing.' }

Push-Location -LiteralPath $repositoryRoot
try {
    if (-not [string]::IsNullOrWhiteSpace((Get-NativeText -FilePath $git -Arguments @('status', '--porcelain=v1')))) { throw 'The repository worktree must be clean before publishing.' }
    if ((Get-NativeText -FilePath $git -Arguments @('branch', '--show-current')) -cne 'main') { throw 'A release must be published from the main branch.' }
    $originUrl = Get-NativeText -FilePath $git -Arguments @('remote', 'get-url', 'origin')
    $canonicalOrigin = 'https://github.com/LeiQingliang/windows-wifi-5ghz-optimizer.git'
    if ($originUrl -cne $canonicalOrigin) { throw ('The origin remote must exactly equal ' + $canonicalOrigin) }

    [void](Invoke-NativeChecked -FilePath $git -Arguments @('fetch', '--prune', 'origin', 'main'))
    [void](Invoke-NativeChecked -FilePath $git -Arguments @('fetch', 'origin', '--tags'))
    $head = Get-NativeText -FilePath $git -Arguments @('rev-parse', 'HEAD')
    $remoteMain = Get-NativeText -FilePath $git -Arguments @('rev-parse', 'origin/main')
    if ($head -cne $remoteMain) { throw 'HEAD must exactly equal origin/main.' }

    $tagObjectType = Get-NativeText -FilePath $git -Arguments @('cat-file', '-t', ('refs/tags/' + $Tag))
    if ($tagObjectType -cne 'tag') { throw 'The release tag must be an annotated tag.' }
    $tagCommit = Get-NativeText -FilePath $git -Arguments @('rev-list', '-n', '1', $Tag)
    if ($tagCommit -cne $head) { throw 'The annotated release tag must resolve to HEAD and origin/main.' }
    $remoteTagLines = (Get-NativeText -FilePath $git -Arguments @('ls-remote', '--tags', 'origin', ('refs/tags/' + $Tag), ('refs/tags/' + $Tag + '^{}'))) -split "`r?`n"
    $remotePeeled = @($remoteTagLines | Where-Object { $_ -match [regex]::Escape('refs/tags/' + $Tag + '^{}') })
    if ($remotePeeled.Count -ne 1 -or ($remotePeeled[0] -split "`t", 2)[0] -cne $head) { throw 'The remote annotated tag is missing or does not resolve to HEAD.' }
    $githubTagRef = (Get-NativeText -FilePath $gh -Arguments @('api', '--hostname', 'github.com', ('repos/' + $Repository + '/git/ref/tags/' + $Tag))) | ConvertFrom-Json
    if ([string]$githubTagRef.object.type -cne 'tag' -or [string]::IsNullOrWhiteSpace([string]$githubTagRef.object.sha)) { throw 'GitHub does not expose the release ref as an annotated tag object.' }
    $githubTagObject = (Get-NativeText -FilePath $gh -Arguments @('api', '--hostname', 'github.com', ('repos/' + $Repository + '/git/tags/' + [string]$githubTagRef.object.sha))) | ConvertFrom-Json
    if ([string]$githubTagObject.object.type -cne 'commit' -or [string]$githubTagObject.object.sha -cne $head) { throw 'The GitHub annotated tag does not directly target HEAD and origin/main.' }

    if (-not [Environment]::Is64BitOperatingSystem) { throw 'Publishing requires 64-bit Windows so both PowerShell architectures can be tested.' }
    $nativeArchitecture = Get-NativeProcessorArchitecture
    if ($nativeArchitecture -ne 0x8664) { throw 'Publishing requires a native AMD64 Windows build host so the x64 and x86 release environments are unambiguous.' }
    $x64PowerShell = if ([Environment]::Is64BitProcess) {
        Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
    }
    else {
        Join-Path $env:SystemRoot 'Sysnative\WindowsPowerShell\v1.0\powershell.exe'
    }
    $x86PowerShell = Join-Path $env:SystemRoot 'SysWOW64\WindowsPowerShell\v1.0\powershell.exe'
    foreach ($gate in @([pscustomobject]@{ Name = 'x64'; Path = $x64PowerShell }, [pscustomobject]@{ Name = 'x86'; Path = $x86PowerShell })) {
        if (-not (Test-Path -LiteralPath $gate.Path -PathType Leaf)) { throw ('Windows PowerShell gate executable is missing: ' + $gate.Path) }
        Write-Host ('Running offline release gate under Windows PowerShell 5.1 ' + $gate.Name + '...') -ForegroundColor Cyan
        $gateResult = Invoke-NativeChecked -FilePath $gate.Path -Arguments @('-NoLogo', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $repositoryRoot 'tests\Test-Release.ps1'))
        if (-not [string]::IsNullOrWhiteSpace($gateResult.Output)) { Write-Host $gateResult.Output }
    }

    $temporaryRoot = [IO.Path]::Combine([IO.Path]::GetTempPath(), ('WiFi5GOptimizerPublish-' + [guid]::NewGuid().ToString('N')))
    [void][IO.Directory]::CreateDirectory($temporaryRoot)
    try {
        $packageRoot = Join-Path $temporaryRoot 'package'
        [void][IO.Directory]::CreateDirectory($packageRoot)
        Assert-CleanDirectory -Path $packageRoot
        $packageResult = Invoke-NativeChecked -FilePath $x64PowerShell -Arguments @(
            '-NoLogo',
            '-NoProfile',
            '-NonInteractive',
            '-ExecutionPolicy',
            'Bypass',
            '-File',
            (Join-Path $repositoryRoot 'tools\New-ReleasePackage.ps1'),
            '-OutputDirectory',
            $packageRoot
        )
        if (-not [string]::IsNullOrWhiteSpace($packageResult.Output)) { Write-Host $packageResult.Output }
        $packageName = 'WiFi-5GHz-Optimizer-v' + $version
        $package = [pscustomobject]@{
            ZipPath = Join-Path $packageRoot ($packageName + '.zip')
            NotesPath = Join-Path $packageRoot 'RELEASE_NOTES.md'
            AssetChecksumsPath = Join-Path $packageRoot 'RELEASE-ASSETS-SHA256.txt'
        }
        $assetPaths = @(
            (Join-Path $repositoryRoot 'dist\WiFi_5GHz_OneClick_Optimizer.bat'),
            (Join-Path $repositoryRoot 'dist\WiFi_5GHz_Emergency_Restore.bat'),
            (Join-Path $repositoryRoot 'dist\SHA256SUMS.txt'),
            (Join-Path $repositoryRoot 'dist\release-manifest.json'),
            ([string]$package.ZipPath),
            ([string]$package.AssetChecksumsPath)
        )
        $expectedAssets = @{}
        foreach ($path in $assetPaths) {
            if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw ('Release asset is missing: ' + $path) }
            $name = [IO.Path]::GetFileName($path)
            if ($expectedAssets.ContainsKey($name)) { throw ('Duplicate release asset name: ' + $name) }
            $expectedAssets[$name] = [pscustomobject]@{
                Length = (Get-Item -LiteralPath $path).Length
                Sha256 = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash.ToUpperInvariant()
            }
        }
        $requiredAssetNames = @(
            'WiFi_5GHz_OneClick_Optimizer.bat',
            'WiFi_5GHz_Emergency_Restore.bat',
            'SHA256SUMS.txt',
            'release-manifest.json',
            ('WiFi-5GHz-Optimizer-' + $Tag + '.zip'),
            'RELEASE-ASSETS-SHA256.txt'
        )
        if ($expectedAssets.Count -ne $requiredAssetNames.Count) { throw 'The local release asset set is incomplete.' }
        foreach ($name in $requiredAssetNames) {
            if (-not $expectedAssets.ContainsKey($name)) { throw ('Required release asset is missing: ' + $name) }
        }
        $expectedTitle = 'WiFi 5GHz Optimizer ' + $Tag
        $expectedBody = Normalize-ReleaseBody -Value ([IO.File]::ReadAllText([string]$package.NotesPath))

        $existing = Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'view', $Tag, '--repo', $qualifiedRepository, '--json', 'tagName,isDraft,isPrerelease,name,body,assets') -AllowFailure
        if ($existing.ExitCode -eq 0) {
            $existingRelease = $existing.Output | ConvertFrom-Json
            if (-not [bool]$existingRelease.isDraft) { throw 'A published Release already exists for this tag; published assets are immutable by project policy.' }
            [void](Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'edit', $Tag, '--repo', $qualifiedRepository, '--draft', '--prerelease=false', '--title', $expectedTitle, '--notes-file', ([string]$package.NotesPath)))
        }
        else {
            if ($existing.Output -notmatch '(?i)release not found|HTTP 404') { throw ('Unable to determine whether a Release already exists: ' + $existing.Output) }
            [void](Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'create', $Tag, '--repo', $qualifiedRepository, '--draft', '--verify-tag', '--title', $expectedTitle, '--notes-file', ([string]$package.NotesPath)))
        }

        $uploadArguments = @('release', 'upload', $Tag, '--repo', $qualifiedRepository, '--clobber') + $assetPaths
        [void](Invoke-NativeChecked -FilePath $gh -Arguments $uploadArguments)
        $draft = (Get-NativeText -FilePath $gh -Arguments @('release', 'view', $Tag, '--repo', $qualifiedRepository, '--json', 'tagName,isDraft,isPrerelease,name,body,assets')) | ConvertFrom-Json
        if ($draft.tagName -cne $Tag -or -not [bool]$draft.isDraft -or [bool]$draft.isPrerelease -or [string]$draft.name -cne $expectedTitle -or (Normalize-ReleaseBody -Value ([string]$draft.body)) -cne $expectedBody) { throw 'Draft Release identity or metadata failed verification.' }
        $remoteNames = @($draft.assets | ForEach-Object { [string]$_.name })
        if ($remoteNames.Count -ne $expectedAssets.Count) { throw 'The draft Release asset count is incorrect.' }
        foreach ($name in $expectedAssets.Keys) {
            $remoteAsset = @($draft.assets | Where-Object { [string]$_.name -ceq $name })
            if ($remoteAsset.Count -ne 1 -or [long]$remoteAsset[0].size -ne [long]$expectedAssets[$name].Length) { throw ('Draft Release asset metadata mismatch: ' + $name) }
        }

        $downloadRoot = Join-Path $temporaryRoot 'download-verification'
        [void][IO.Directory]::CreateDirectory($downloadRoot)
        Assert-CleanDirectory -Path $downloadRoot
        [void](Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'download', $Tag, '--repo', $qualifiedRepository, '--dir', $downloadRoot))
        $downloaded = @(Get-ChildItem -LiteralPath $downloadRoot -File)
        if ($downloaded.Count -ne $expectedAssets.Count) { throw 'Downloaded draft asset count is incorrect.' }
        foreach ($name in $expectedAssets.Keys) {
            $downloadedPath = Join-Path $downloadRoot $name
            if (-not (Test-Path -LiteralPath $downloadedPath -PathType Leaf)) { throw ('Downloaded draft asset is missing: ' + $name) }
            $actual = Get-Item -LiteralPath $downloadedPath
            $actualHash = (Get-FileHash -LiteralPath $downloadedPath -Algorithm SHA256).Hash.ToUpperInvariant()
            if ($actual.Length -ne [long]$expectedAssets[$name].Length -or $actualHash -cne [string]$expectedAssets[$name].Sha256) { throw ('Downloaded draft asset failed byte verification: ' + $name) }
        }

        [void](Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'edit', $Tag, '--repo', $qualifiedRepository, '--draft=false', '--latest'))
        $published = (Get-NativeText -FilePath $gh -Arguments @('release', 'view', $Tag, '--repo', $qualifiedRepository, '--json', 'tagName,isDraft,isPrerelease,isImmutable,name,body,url')) | ConvertFrom-Json
        $latestTag = Get-NativeText -FilePath $gh -Arguments @('release', 'view', '--repo', $qualifiedRepository, '--json', 'tagName', '--jq', '.tagName')
        if ($published.tagName -cne $Tag -or [bool]$published.isDraft -or [bool]$published.isPrerelease -or -not [bool]$published.isImmutable -or [string]$published.name -cne $expectedTitle -or (Normalize-ReleaseBody -Value ([string]$published.body)) -cne $expectedBody -or $latestTag -cne $Tag) { throw 'Final published Release state or metadata verification failed.' }

        $releaseAttestation = $null
        for ($attempt = 1; $attempt -le 10; $attempt++) {
            $releaseAttestation = Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'verify', $Tag, '--repo', $qualifiedRepository) -AllowFailure
            if ($releaseAttestation.ExitCode -eq 0) { break }
            if ($attempt -lt 10) { Start-Sleep -Seconds 3 }
        }
        if ($null -eq $releaseAttestation -or $releaseAttestation.ExitCode -ne 0) { throw 'GitHub immutable Release attestation verification failed after publication.' }
        foreach ($path in $assetPaths) {
            [void](Invoke-NativeChecked -FilePath $gh -Arguments @('release', 'verify-asset', $Tag, $path, '--repo', $qualifiedRepository))
        }
        Write-Host ('Published, immutable, attested and byte-verified: ' + [string]$published.url) -ForegroundColor Green
    }
    finally {
        if (-not [string]::IsNullOrWhiteSpace([string]$temporaryRoot) -and (Test-Path -LiteralPath $temporaryRoot)) {
            $resolvedTemporary = [IO.Path]::GetFullPath($temporaryRoot)
            $systemTemporary = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
            if ($resolvedTemporary.StartsWith($systemTemporary, [StringComparison]::OrdinalIgnoreCase) -and [IO.Path]::GetFileName($resolvedTemporary).StartsWith('WiFi5GOptimizerPublish-', [StringComparison]::Ordinal)) {
                try { [IO.Directory]::Delete($resolvedTemporary, $true) } catch { Write-Warning 'Temporary release verification files could not be removed.' }
            }
        }
    }
}
finally {
    Pop-Location
}
