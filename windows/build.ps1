[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$RuntimeRoot,
    [Parameter(Mandatory)][string]$Destination
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$runtime = (Resolve-Path -LiteralPath $RuntimeRoot).Path
$out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if (Test-Path -LiteralPath $out) { throw 'Choose a new, empty destination path that does not yet exist.' }
$files = @(
    'D3D12\D3D12Core.dll',
    'D3D12\d3d12SDKLayers.dll',
    'fsr\amd_fidelityfx_framegeneration_dx12.dll',
    'fsr\amd_fidelityfx_loader_dx12.dll',
    'fsr\amd_fidelityfx_upscaler_dx12.dll',
    'msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll'
)
foreach ($file in $files) {
    if (!(Test-Path -LiteralPath "$runtime\bin\$file" -PathType Leaf)) {
        throw "Missing bin\$file. Select the Larp folder from a trusted Windows FULL package."
    }
}
Push-Location -LiteralPath $repo
try {
    & cargo build --release --locked --target-dir "$repo\target" -p larp
    if ($LASTEXITCODE -ne 0) { throw 'Cargo build failed.' }
    $shaders = Join-Path $repo 'target\shader-replace'
    if (@(Get-ChildItem -LiteralPath "$shaders\no-ray-queries" -Filter '*.dxil' -File).Count -lt 5) {
        throw 'Missing GTX shadow shaders. Check your Windows SDK and DXC.'
    }
    New-Item -ItemType Directory -Path $out -ErrorAction Stop | Out-Null
    foreach ($file in $files) {
        $dst = Join-Path $out "bin\$file"
        [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($dst)) | Out-Null
        Copy-Item -LiteralPath "$runtime\bin\$file" -Destination $dst
    }
    Copy-Item -LiteralPath "$repo\target\release\larp.exe" -Destination "$out\bin"
    Copy-Item -LiteralPath $shaders -Destination "$out\bin" -Recurse
    Copy-Item -LiteralPath "$repo\LICENSE","$PSScriptRoot\Play.cmd" -Destination $out
    Copy-Item -LiteralPath "$PSScriptRoot\play.ps1" -Destination "$out\bin"
    Write-Host "Ready. Open $out\Play.cmd"
} finally { Pop-Location }
