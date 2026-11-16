<#
  安装/更新 h3-vdrama skill
  用法：  .\install.ps1            （复制到 ~/.dsh/skills/h3-vdrama）
          .\install.ps1 -Link      （建目录联接，改本目录即生效）
#>
param([switch]$Link)

$src = $PSScriptRoot
$dst = Join-Path $env:USERPROFILE ".dsh\skills\h3-vdrama"

if ($Link) {
  if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
  New-Item -ItemType Junction -Path $dst -Target $src | Out-Null
  Write-Host "已建立目录联接：$dst -> $src" -ForegroundColor Green
} else {
  if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
  Copy-Item $src $dst -Recurse -Force
  Write-Host "已复制到：$dst" -ForegroundColor Green
}

Write-Host ""
Write-Host "验证："
Get-ChildItem $dst | Select-Object Name | Format-Table -AutoSize
Write-Host "重启会话后生效（或在会话中提「分镜」）。" -ForegroundColor Cyan
