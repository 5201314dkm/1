# Fetch Toutiao hot board / Bilibili ranking top-N (Windows PowerShell 5.1)
# Usage:
#   powershell -ExecutionPolicy Bypass -File .\fetch-hot.ps1
#   powershell -ExecutionPolicy Bypass -File .\fetch-hot.ps1 -Top 5
#   powershell -ExecutionPolicy Bypass -File .\fetch-hot.ps1 -Only toutiao
# Note: this file is intentionally ASCII-only so PowerShell 5.1 parses it
#       correctly regardless of BOM / code page.
param(
    [int]$Top = 10,
    [ValidateSet('all', 'toutiao', 'bilibili')]
    [string]$Only = 'all'
)

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$UA = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0 Safari/537.36'

function Get-ToutiaoHot {
    param([int]$Count = 10)

    $url = 'https://www.toutiao.com/hot-event/hot-board/?origin=toutiao_pc'
    $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30 -Headers @{
        'User-Agent' = $UA
        'Referer'    = 'https://www.toutiao.com/'
    }
    $json = $resp.Content | ConvertFrom-Json

    Write-Output '### Toutiao hot board (raw hot value)'
    Write-Output ''
    Write-Output '| # | Title | Hot value | Link |'
    Write-Output '| --- | --- | --- | --- |'

    $i = 0
    foreach ($item in $json.data) {
        if ($i -ge $Count) { break }
        $i++
        $link = ($item.Url -split '\?')[0]
        $title = $item.Title -replace '\|', '\|'
        Write-Output "| $i | $title | $($item.HotValue) | $link |"
    }
    Write-Output ''
}

function Get-BilibiliRank {
    param([int]$Count = 10)

    $url = 'https://api.bilibili.com/x/web-interface/ranking/v2?rid=0&type=all'
    $resp = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30 -Headers @{
        'User-Agent' = $UA
        'Referer'    = 'https://www.bilibili.com/'
    }
    $json = $resp.Content | ConvertFrom-Json

    Write-Output '### Bilibili popular ranking (views, composite order)'
    Write-Output ''
    Write-Output '| # | Title | Views | Link |'
    Write-Output '| --- | --- | --- | --- |'

    $i = 0
    foreach ($v in $json.data.list) {
        if ($i -ge $Count) { break }
        $i++
        $title = $v.title -replace '\|', '\|'
        Write-Output "| $i | $title | $($v.stat.view) | https://www.bilibili.com/video/$($v.bvid) |"
    }
    Write-Output ''
}

try {
    if ($Only -eq 'all' -or $Only -eq 'toutiao') { Get-ToutiaoHot -Count $Top }
    if ($Only -eq 'all' -or $Only -eq 'bilibili') { Get-BilibiliRank -Count $Top }
}
catch {
    Write-Output "Fetch failed: $($_.Exception.Message)"
    exit 1
}
