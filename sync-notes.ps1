# notes -> content/posts 单向同步
# 只复制 notes\40-输出 下的 .md，保留 front matter，写入 UTF-8 无 BOM
$ErrorActionPreference = 'Stop'

$root    = Split-Path -Parent $MyInvocation.MyCommand.Path
$source  = Join-Path $root 'notes\40-输出'
$target  = Join-Path $root 'content\posts'
$utf8    = New-Object System.Text.UTF8Encoding($false)

if (-not (Test-Path $source)) {
    Write-Host "源目录不存在：$source" -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $target)) {
    New-Item -ItemType Directory -Path $target -Force | Out-Null
}

$files = Get-ChildItem -Path $source -Filter *.md -File
if ($files.Count -eq 0) {
    Write-Host "40-输出 中没有可同步的笔记。" -ForegroundColor Yellow
    exit 0
}

$count = 0
foreach ($file in $files) {
    $text = [System.IO.File]::ReadAllText($file.FullName, $utf8)
    # 去掉 BOM 残留
    $text = $text.TrimStart([char]0xFEFF)
    if (-not $text.StartsWith('---')) {
        Write-Host "跳过（缺少 front matter）：$($file.Name)" -ForegroundColor Yellow
        continue
    }
    $dest = Join-Path $target $file.Name
    [System.IO.File]::WriteAllText($dest, $text, $utf8)
    $count++
    Write-Host "同步：$($file.Name)" -ForegroundColor Green
}
Write-Host "完成，共 $count 篇。" -ForegroundColor Cyan
