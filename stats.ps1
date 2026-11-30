# stats.ps1 - Consulta Permanente Real-Time (Abacus Permanent DB em Paralelo)
$ErrorActionPreference = "SilentlyContinue"
$sw = [System.Diagnostics.Stopwatch]::StartNew()

$cachePath = Join-Path $PSScriptRoot "stats_cache.json"
$keys = @(
    @{ id = "total_executions";  label = "TOTAL GERAL DE EXECUCOES (Sem Duplicar)" },
    @{ id = "loader_executions"; label = "Execucoes via Loader Universal (/loader.lua)" },
    @{ id = "towers-unlock";     label = "Towers of Fortune - Unlock All + Custom Capes" },
    @{ id = "pingapong-unlock";  label = "PING A PONG [UPD 1] - Unlock All + P2P Sync" },
    @{ id = "sidespin-unlock";   label = "Sidespin | 8 Ball Pool & Sinuca (v2.2)" },
    @{ id = "volleyball-unlock"; label = "Volleyball Legends - Unlock All & P2P Sync" },
    @{ id = "hussvalley-unlock"; label = "Huss Valley - Knife & Emote Unlock All" },
    @{ id = "boxing-unlock";     label = "Ragdoll Boxing 3D - Unlock All" },
    @{ id = "primedash-unlock";  label = "Prime Dash - Unlock All & Instant GUI" },
    @{ id = "wolvot-3d";         label = "Wolvot 3D - Turbo Soccer Bot & Unlock All" },
    @{ id = "wolvot-2d";         label = "Wolvot 2D - Car Soccer / Sideswipe Bot" },
    @{ id = "chessduels-unlock"; label = "Chess Duels - Unlock All + VIP" },
    @{ id = "chess-ai";          label = "Chess Duels - Chess AI Bot" },
    @{ id = "subway-livesplit";  label = "Subway Surfing - LiveSplit Timer" }
)

$counts = @{}
foreach ($k in $keys) { $counts[$k.id] = 0 }

# Consulta paralela via HttpClient assincrono (todos os 14 contadores simultaneamente em ~300ms!)
Add-Type -AssemblyName System.Net.Http
$client = New-Object System.Net.Http.HttpClient
$client.Timeout = [TimeSpan]::FromSeconds(4)

$tasks = @{}
foreach ($k in $keys) {
    $id = $k.id
    $tasks[$id] = $client.GetStringAsync("https://abacus.jasoncameron.dev/get/ydx_script_vault/$id")
}

foreach ($k in $keys) {
    $id = $k.id
    try {
        $json = $tasks[$id].GetAwaiter().GetResult()
        if ($json) {
            $obj = $json | ConvertFrom-Json
            if ($null -ne $obj.value) {
                $counts[$id] = [int]$obj.value
            }
        }
    } catch {}
}
$client.Dispose()

# Garante que o total geral seja pelo menos a soma de todos os scripts individuais
$sumScripts = 0
foreach ($k in $keys) {
    if ($k.id -ne "total_executions" -and $k.id -ne "loader_executions") {
        $sumScripts += [int]$counts[$k.id]
    }
}
if ($sumScripts -gt [int]$counts["total_executions"]) {
    $counts["total_executions"] = $sumScripts
}

@{
    updatedAt = (Get-Date).ToString("o")
    counts    = $counts
} | ConvertTo-Json -Depth 4 | Set-Content -Path $cachePath -Encoding UTF8

$sw.Stop()
Write-Output "======================================================================"
Write-Output ("   YDX SCRIPT VAULT // TELEMETRIA PERMANENTE REAL ({0} ms)" -f $sw.ElapsedMilliseconds)
Write-Output "======================================================================"
foreach ($item in $keys) {
    $cnt = [int]$counts[$item.id]
    Write-Output ("{0,-50} : {1,8} execucoes" -f $item.label, $cnt)
    if ($item.id -eq "loader_executions") {
        Write-Output "----------------------------------------------------------------------"
    }
}
Write-Output "======================================================================"
