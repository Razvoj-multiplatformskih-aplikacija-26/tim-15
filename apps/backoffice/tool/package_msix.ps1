param(
    [string]$BuildNumber = "1",
    [string]$ServerUrl = "http://localhost:8080",
    [switch]$SkipBuild
)

$ErrorActionPreference = "Stop"

# Builds the Windows backoffice and packages it as an MSIX with the
# Windows SDK's makeappx tool. The package is unsigned; signing can be
# added later with signtool once a certificate is available.

$repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path
$project = Join-Path $repoRoot "apps\backoffice"

if (-not $SkipBuild) {
    Push-Location $project
    try {
        flutter build windows --release --dart-define=SERVER_URL=$ServerUrl
        if ($LASTEXITCODE -ne 0) { throw "flutter build windows failed" }
    }
    finally {
        Pop-Location
    }
}

$release = Join-Path $project "build\windows\x64\runner\Release"
if (-not (Test-Path $release)) {
    throw "Windows release output not found at $release"
}

# Find the built executable (named after the pubspec).
$exe = Get-ChildItem $release -Filter *.exe | Select-Object -First 1
if (-not $exe) { throw "No executable found in $release" }

$stage = Join-Path $project "build\msix\stage"
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item -Recurse (Join-Path $release "*") $stage

$number = [Math]::Min([int]$BuildNumber, 65535)
$version = "1.0.0.$number"

$manifest = @"
<?xml version="1.0" encoding="utf-8"?>
<Package xmlns="http://schemas.microsoft.com/appx/manifest/foundation/windows10" xmlns:uap="http://schemas.microsoft.com/appx/manifest/uap/windows10" xmlns:rescap="http://schemas.microsoft.com/appx/manifest/foundation/windows10/restrictedcapabilities">
  <Identity Name="com.tim15.scoreboard.backoffice" Version="$version" Publisher="CN=Scoreboard" ProcessorArchitecture="x64" />
  <Properties>
    <DisplayName>Scoreboard Backoffice</DisplayName>
    <PublisherDisplayName>Scoreboard</PublisherDisplayName>
    <Description>Scoreboard Management System backoffice</Description>
    <Logo>Assets\StoreLogo.png</Logo>
  </Properties>
  <Dependencies>
    <TargetDeviceFamily Name="Windows.Desktop" MinVersion="10.0.17763.0" MaxVersionTested="10.0.26100.0" />
  </Dependencies>
  <Resources>
    <Resource Language="en-us" />
  </Resources>
  <Applications>
    <Application Id="ScoreboardBackoffice" Executable="$($exe.Name)" EntryPoint="Windows.FullTrustApplication">
      <uap:VisualElements DisplayName="Scoreboard Backoffice" Description="Scoreboard Management System backoffice" BackgroundColor="transparent" Square150x150Logo="Assets\Square150x150Logo.png" Square44x44Logo="Assets\Square44x44Logo.png" />
    </Application>
  </Applications>
  <Capabilities>
    <rescap:Capability Name="runFullTrust" />
  </Capabilities>
</Package>
"@

# The VisualElements logos are required by the schema; generate simple
# placeholder PNGs when the Flutter template did not provide them.
$assets = Join-Path $stage "Assets"
New-Item -ItemType Directory -Force -Path $assets | Out-Null

function New-SolidPng([string]$path, [int]$size) {
    Add-Type -AssemblyName System.Drawing
    $bmp = New-Object System.Drawing.Bitmap($size, $size)
    $graphics = [System.Drawing.Graphics]::FromImage($bmp)
    $graphics.Clear([System.Drawing.Color]::FromArgb(255, 108, 63, 239))
    $graphics.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

New-SolidPng (Join-Path $assets "Square150x150Logo.png") 150
New-SolidPng (Join-Path $assets "Square44x44Logo.png") 44
New-SolidPng (Join-Path $assets "StoreLogo.png") 50

Set-Content -Path (Join-Path $stage "AppxManifest.xml") -Value $manifest -Encoding UTF8

$makeappx = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin" -Recurse -Filter makeappx.exe -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -match "\\x64\\" } |
    Select-Object -First 1
if (-not $makeappx) { throw "makeappx.exe (Windows SDK) not found" }

$dist = Join-Path $repoRoot "dist"
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$msix = Join-Path $dist "scoreboard-backoffice-$version.msix"
if (Test-Path $msix) { Remove-Item -Force $msix }

& $makeappx.FullName pack /d $stage /p $msix
if ($LASTEXITCODE -ne 0) { throw "makeappx pack failed" }

Write-Host "Created MSIX package: $msix"