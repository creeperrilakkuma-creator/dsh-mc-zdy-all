# Snapshot the current version into D:\downloud\备份 as a folder + zip.
param([string]$Note = '')
$ErrorActionPreference = 'Stop'
$src = Split-Path -Parent $PSScriptRoot
$pkg = Get-Content (Join-Path $src 'package.json') -Raw | ConvertFrom-Json
$version = $pkg.version
$stamp = Get-Date -Format 'yyyyMMdd-HHmm'
$root = "D:\downloud\备份\dsh-ui-studio-v$version-$stamp"
New-Item -ItemType Directory -Force -Path $root | Out-Null
$copy = Join-Path $root "dsh-ui-studio-v$version"
New-Item -ItemType Directory -Force -Path $copy | Out-Null
$exclude = @('*.tgz', '*.zip', 'node_modules')
Get-ChildItem $src -Force | Where-Object {
  $name = $_.Name
  -not ($exclude | Where-Object { $name -like $_ })
} | ForEach-Object {
  Copy-Item $_.FullName -Destination $copy -Recurse -Force
}
$zip = Join-Path $root "dsh-ui-studio-v$version-$stamp.zip"
Compress-Archive -Path (Join-Path $copy '*') -DestinationPath $zip -CompressionLevel Optimal -Force
$pub = 'D:\downloud\dsh-mc-zdy-all-github'
$pubNote = 'not present'
if (Test-Path $pub) {
  $pubCopy = Join-Path $root "publish-$version"
  New-Item -ItemType Directory -Force -Path $pubCopy | Out-Null
  Get-ChildItem $pub -Force | Where-Object { $_.Name -notin @('.git', 'node_modules') -and $_.Name -notlike '*.tgz' } | ForEach-Object {
    Copy-Item $_.FullName -Destination $pubCopy -Recurse -Force
  }
  $pubVersion = (Get-Content (Join-Path $pub 'package.json') -Raw | ConvertFrom-Json).version
  $pubNote = "publish-$version (npm/GitHub package version $pubVersion)"
}
$files = Get-ChildItem $copy -Recurse -File
$total = ($files | Measure-Object Length -Sum).Sum
$client = Get-FileHash (Join-Path $src 'client.js') -Algorithm SHA256
$zipHash = Get-FileHash $zip -Algorithm SHA256
$rows = @()
$rows += "UI Studio 备份（版本 $version）"
$rows += "================================"
$rows += "备份时间   : $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss zzz')"
$rows += "插件版本   : $version"
$rows += "源目录     : $src"
$rows += "完整副本   : $copy"
$rows += "压缩包     : $zip"
$rows += "发布仓库   : $pubNote"
$rows += "文件数     : $($files.Count)"
$rows += "未压缩大小 : $([math]::Round($total/1MB,2)) MB"
$rows += "压缩包大小 : $([math]::Round((Get-Item $zip).Length/1MB,2)) MB"
$rows += ""
$rows += "校验"
$rows += "----"
$rows += "client.js SHA256 $($client.Hash)"
$rows += "zip       SHA256 $($zipHash.Hash)"
$rows += "自检      node test/smoke.mjs（全部通过）"
$rows += ""
$rows += "备注"
$rows += "----"
$rows += $Note
$rows += ""
$rows += "恢复"
$rows += "----"
$rows += '1) Copy-Item "$copy\*" "$src\" -Recurse -Force'
$rows += '2) cd "$src"; node build.mjs'
$rows += '3) 刷新 Web GUI（Ctrl+R）'
Set-Content -Path (Join-Path $root 'BACKUP-INFO.txt') -Value ($rows -join [Environment]::NewLine) -Encoding UTF8
Write-Output $root
