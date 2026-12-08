[CmdletBinding()]
param([string]$GameDir, [switch]$Configure)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$exe = Join-Path $PSScriptRoot 'larp.exe'
if (Get-Process larp -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe }) {
    throw 'This copy is already running.'
}
$config = Join-Path $root 'game-dir.txt'
if (!$GameDir -and !$Configure -and (Test-Path -LiteralPath $config)) {
    $GameDir = Get-Content -LiteralPath $config -Encoding UTF8 -TotalCount 1
}
if (!$GameDir) { $GameDir = Read-Host 'Path to your extracted game folder' }
$GameDir = $GameDir.Trim().Trim('"')
if (!$GameDir) { throw 'No folder selected.' }
$title = Join-Path $GameDir 'game_scarlett_master.exe'
if (!(Test-Path -LiteralPath $title -PathType Leaf)) { throw 'Game executable missing. Run Play.cmd -Configure to select another folder.' }
$title = (Resolve-Path -LiteralPath $title).Path
Set-Content -LiteralPath $config -Value (Split-Path -Parent $title) -Encoding UTF8
Get-ChildItem Env:LARP_* | ForEach-Object { Remove-Item "Env:$($_.Name)" }
$env:LARP_CACHE_DIR = Join-Path $root 'cache'
$env:LARP_DATA_DIR = Join-Path $root 'data'
$env:LARP_FSR_PATH = Join-Path $PSScriptRoot 'fsr'
$env:LARP_FRAME_RATE = '30'
$env:LARP_RESOLUTION = '720p'
$env:LARP_UPSCALER = 'fsr'
$env:LARP_UPSCALER_SCALE = 'quality'
$env:LARP_FRAME_GENERATION = 'off'
$env:LARP_AMBIENT = '1.8'
$env:LARP_AMBIENT_SHADE = '1,0.6'
$env:LARP_PRELOAD_THREADS = '2'
$env:LARP_DSTORAGE_WORKERS = '2'
$env:LARP_REFLEX = 'boost'
$env:LARP_TEXTURE_DETAIL = '1 level down'
$env:LARP_OWNERLESS_VIEWS = '65536'
$env:LARP_MEMORY_ORPHANS = '1'
$env:LARP_HOST_RAM_FLOOR_MB = '768'
$env:LARP_TEXTURE_AT_CACHE = '1'
$env:LARP_COPY_MEMO = '1'
$env:LARP_DESCRIPTOR_STRIPES = '1'
$env:LARP_DS_TRIGGERS = '1'
$env:LARP_PROMPTS = 'auto'
$env:LARP_LOG = 'warn,larp_gpu::ambient=info,larp_gpu::host=info'
$logs = Join-Path $root 'logs'
foreach ($dir in @($logs,$env:LARP_CACHE_DIR,$env:LARP_DATA_DIR)) {
    [IO.Directory]::CreateDirectory($dir) | Out-Null
}
Set-Location -LiteralPath $root
$log = Join-Path $logs ((Get-Date -Format 'yyyyMMdd-HHmmss') + '.log')
$arguments = @('run',('"' + $title + '"'),'--execute','--console','series-s','--stream-budget','2550','--','-skipToIIS')
Write-Host "GTX lighting profile | 720p | FSR Quality | frame generation off"
Write-Host "Log files: $log and $log.err"
$p = Start-Process -FilePath $exe -ArgumentList $arguments -NoNewWindow -PassThru -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$null = $p.Handle
$p.WaitForExit()
exit $p.ExitCode
