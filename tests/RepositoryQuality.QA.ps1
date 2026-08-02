[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

$required = @(
    'README.md', 'README.en.md', 'LICENSE', 'SECURITY.md', 'SUPPORT.md', 'CONTRIBUTING.md',
    'CODE_OF_CONDUCT.md', 'GOVERNANCE.md', 'CHANGELOG.md', 'VERSION', '.gitattributes',
    '.github\CODEOWNERS', '.github\dependabot.yml', '.github\PULL_REQUEST_TEMPLATE.md',
    '.github\ISSUE_TEMPLATE\bug_report.yml', '.github\ISSUE_TEMPLATE\compatibility_report.yml',
    '.github\ISSUE_TEMPLATE\feature_request.yml', '.github\ISSUE_TEMPLATE\config.yml',
    'docs\ARCHITECTURE.md', 'docs\THREAT_MODEL.md', 'docs\COMPATIBILITY.md',
    'docs\RECOVERY.md', 'docs\RELEASING.md', 'tools\Publish-Release.ps1'
)
foreach ($relative in $required) {
    Assert-True (Test-Path -LiteralPath (Join-Path $repositoryRoot $relative) -PathType Leaf) ('Required repository file is missing: ' + $relative)
}

$version = [IO.File]::ReadAllText((Join-Path $repositoryRoot 'VERSION')).Trim()
$manifest = Get-Content -LiteralPath (Join-Path $repositoryRoot 'dist\release-manifest.json') -Raw | ConvertFrom-Json
Assert-True ($version -ceq [string]$manifest.version -and $version -match '^\d+\.\d+\.\d+$') 'VERSION and release manifest are inconsistent.'

$readme = [IO.File]::ReadAllText((Join-Path $repositoryRoot 'README.md'))
$english = [IO.File]::ReadAllText((Join-Path $repositoryRoot 'README.en.md'))
foreach ($hash in @(
    'AA49F19C12F71CAE92A016BEA0E390519F107FAC7E1679EBCB487BB5592135A1',
    '09BAECC2010972F5D6D73F8689F85807A77C1BB8981AB7B604E40B5A8FC477A9'
)) {
    Assert-True ($readme.Contains($hash) -and $english.Contains($hash)) ('Published hash missing from a README: ' + $hash)
}
Assert-True ($readme -match '不保证|不能保证' -and $english -match '(?i)does not guarantee|not a forced') 'README safety limitation is missing.'

$markdownFiles = Get-ChildItem -LiteralPath $repositoryRoot -Filter '*.md' -File -Recurse
foreach ($file in $markdownFiles) {
    $text = [IO.File]::ReadAllText($file.FullName)
    foreach ($match in [regex]::Matches($text, '(?<!\!)\[[^\]]+\]\(([^)]+)\)')) {
        $target = $match.Groups[1].Value.Trim().Trim('<', '>')
        if ($target -match '^(?i:https?://|mailto:|#)') { continue }
        $target = ($target -split '#', 2)[0]
        if ([string]::IsNullOrWhiteSpace($target)) { continue }
        $resolved = [IO.Path]::GetFullPath((Join-Path $file.DirectoryName ([uri]::UnescapeDataString($target))))
        Assert-True ($resolved.StartsWith($repositoryRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) ('Markdown link escapes repository: ' + $file.FullName + ' -> ' + $target)
        Assert-True (Test-Path -LiteralPath $resolved) ('Broken relative Markdown link: ' + $file.FullName + ' -> ' + $target)
    }
}

$allFiles = Get-ChildItem -LiteralPath $repositoryRoot -File -Recurse
foreach ($file in $allFiles) {
    Assert-True ($file.FullName -notmatch '(?i)\\(candidate|draft|debug|scratch|outputs?)\\') ('Non-release working material leaked into repository: ' + $file.FullName)
}
$allText = ($allFiles | Where-Object { $_.Extension -in @('.md', '.ps1', '.yml', '.yaml', '.json', '.txt', '.in') } | ForEach-Object { [IO.File]::ReadAllText($_.FullName) }) -join "`n"
Assert-True ($allText -notmatch '(?i)gh[pousr]_[A-Za-z0-9_]{30,}|github_pat_[A-Za-z0-9_]{30,}|-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----') 'Potential credential or private key found.'

$strictUtf8 = New-Object Text.UTF8Encoding($true, $true)
foreach ($script in (Get-ChildItem -LiteralPath $repositoryRoot -Filter '*.ps1' -File -Recurse)) {
    $bytes = [IO.File]::ReadAllBytes($script.FullName)
    Assert-True ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) ('Windows PowerShell 5.1 script lacks a UTF-8 BOM: ' + $script.FullName)
    try {
        $scriptText = $strictUtf8.GetString($bytes, 3, $bytes.Length - 3)
    }
    catch {
        throw ('PowerShell script is not strict UTF-8: ' + $script.FullName)
    }
    Assert-True ($scriptText -notmatch '(?<!\r)\n') ('PowerShell script must use CRLF: ' + $script.FullName)
    $tokens = $null
    $errors = $null
    [void][Management.Automation.Language.Parser]::ParseFile($script.FullName, [ref]$tokens, [ref]$errors)
    Assert-True ($errors.Count -eq 0) ('PowerShell 5.1 AST error in ' + $script.FullName + ': ' + $errors[0].Message)
}

'REPOSITORY_QUALITY_OK'
