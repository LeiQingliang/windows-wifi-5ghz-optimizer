[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$repositoryRoot = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
$expectedDirectory = Join-Path $repositoryRoot 'dist'
$temporaryDirectory = Join-Path ([IO.Path]::GetTempPath()) ('wifi5g_build_' + [guid]::NewGuid().ToString('N'))

function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

try {
    $result = & (Join-Path $PSScriptRoot 'Build-Release.ps1') -SourceDirectory (Join-Path $repositoryRoot 'src') -OutputDirectory $temporaryDirectory -Version '4.1.0'
    foreach ($name in @('WiFi_5GHz_OneClick_Optimizer.bat', 'WiFi_5GHz_Emergency_Restore.bat', 'release-manifest.json', 'SHA256SUMS.txt')) {
        $expected = [IO.File]::ReadAllBytes((Join-Path $expectedDirectory $name))
        $actual = [IO.File]::ReadAllBytes((Join-Path $temporaryDirectory $name))
        Assert-True ($expected.Length -eq $actual.Length) ('Reproducible build length mismatch: ' + $name)
        Assert-True ([Linq.Enumerable]::SequenceEqual([byte[]]$expected, [byte[]]$actual)) ('Reproducible build byte mismatch: ' + $name)
    }
    Assert-True ($result.MainSha256 -ceq 'AA49F19C12F71CAE92A016BEA0E390519F107FAC7E1679EBCB487BB5592135A1') 'Unexpected main artifact hash.'
    Assert-True ($result.RestoreSha256 -ceq '09BAECC2010972F5D6D73F8689F85807A77C1BB8981AB7B604E40B5A8FC477A9') 'Unexpected restore artifact hash.'
}
finally {
    if (Test-Path -LiteralPath $temporaryDirectory) {
        Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force -ErrorAction SilentlyContinue
    }
}

'REPRODUCIBLE_BUILD_OK'
