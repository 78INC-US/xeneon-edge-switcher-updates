[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string] $SetupPath,
    [string] $RepositoryUrl = 'https://github.com/78INC-US/xeneon-edge-switcher-updates.git'
)
$ErrorActionPreference = 'Stop'
$setup = (Resolve-Path -LiteralPath $SetupPath).Path
$product = [Diagnostics.FileVersionInfo]::GetVersionInfo($setup)
if ($product.ProductName -ne 'Xeneon Edge App Switcher' -or
    $product.FileDescription -ne 'Xeneon Edge App Switcher Setup') {
    throw 'Choose a Xeneon Edge App Switcher setup EXE.'
}
$version = [Reflection.AssemblyName]::GetAssemblyName($setup).Version
if ($version -lt [Version]'1.0.16.0') { throw 'This installer does not include the update checker.' }
$hash = (Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash.ToLowerInvariant()
$checkout = Join-Path ([System.IO.Path]::GetTempPath()) ('XeneonEdgePublish-' + [Guid]::NewGuid().ToString('N'))

function Invoke-PublishGit {
    & git @args
    if ($LASTEXITCODE -ne 0) { throw 'Git could not complete the publication.' }
}

Invoke-PublishGit clone --branch main -- $RepositoryUrl $checkout
$manifest = Join-Path $checkout 'latest.txt'
if (Test-Path -LiteralPath $manifest) {
    $current = [Version](Get-Content -LiteralPath $manifest -TotalCount 1)
    if ($version -le $current) { throw "Use a version newer than $current." }
}

$relativePackage = "Xeneon-Edge-App-Switcher-Setup-$version.exe"
$destination = Join-Path $checkout $relativePackage
New-Item -ItemType Directory -Path (Split-Path -Parent $destination) -Force | Out-Null
Copy-Item -LiteralPath $setup -Destination $destination
[IO.File]::WriteAllText($manifest, "$version`n$hash`n", [Text.UTF8Encoding]::new($false))
Invoke-PublishGit -C $checkout add -- latest.txt $relativePackage
Invoke-PublishGit -C $checkout commit -m "Publish Xeneon Edge App Switcher $version"
Invoke-PublishGit -C $checkout push origin HEAD:main
Write-Host "Published $version. End users will see it on their next update check."
