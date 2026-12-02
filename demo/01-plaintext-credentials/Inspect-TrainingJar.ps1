[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [string]$JarPath
)

$ErrorActionPreference = 'Stop'
$jarFile = Get-Item -LiteralPath $JarPath
if ($jarFile.PSIsContainer -or $jarFile.Extension -ne '.jar') {
    throw 'Specify the packaged Employee Service training JAR.'
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$entryPath = 'BOOT-INF/classes/application.properties'
$archive = [System.IO.Compression.ZipFile]::OpenRead($jarFile.FullName)
try {
    $entry = $archive.GetEntry($entryPath)
    if ($null -eq $entry) {
        throw "Entry '$entryPath' is missing. Use the repackaged Spring Boot JAR."
    }

    $tempDirectory = Join-Path ([System.IO.Path]::GetTempPath()) ("employee-demo-01-" + [guid]::NewGuid())
    [System.IO.Directory]::CreateDirectory($tempDirectory) | Out-Null
    $configPath = Join-Path $tempDirectory 'application.properties'
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $configPath)
    Write-Host "Found $entryPath"
    Write-Host "Extracted to $configPath"
    Get-Content -LiteralPath $configPath | Where-Object {
        $_ -match '^spring\.datasource\.(url|username|password)='
    } | ForEach-Object { Write-Host $_ }
    Get-Item -LiteralPath $configPath
}
finally {
    $archive.Dispose()
}
