param(
  [Parameter(Mandatory=$true)][string]$Path,
  [switch]$Quiet
)

# H3 分镜自检 v2
# 检查：标签外中文 / 刀与时间码 / 台词越界 / 字幕锁是否堆否定 / 台词句数 / 床戏段缺规则
$ErrorActionPreference = 'Stop'
$t = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8)
$blocks = [regex]::Matches($t, '```text\r?\n([\s\S]*?)\r?\n```')

if ($blocks.Count -eq 0) { Write-Host "没找到 ```text 提示词块" -ForegroundColor Red; exit 1 }

$bad = 0
$warn = 0
$i = 0

foreach ($b in $blocks) {
  $i++
  $body = $b.Groups[1].Value

  # ── 中文统计 ──
  $inTag = 0
  foreach ($m in [regex]::Matches($body, '<d>([\s\S]*?)</d>')) {
    $inTag += ([regex]::Matches($m.Groups[1].Value, '[\u4e00-\u9fa5]')).Count
  }
  $all = ([regex]::Matches($body, '[\u4e00-\u9fa5]')).Count
  $out = $all - $inTag

  # ── 刀与时间 ──
  $shots = [regex]::Matches($body, '\[Shot (\d+)\]\[(\d\d):(\d\d)\.(\d\d\d)-(\d\d):(\d\d)\.(\d\d\d)\]')
  $last = 0
  foreach ($s in $shots) {
    $last = [int]$s.Groups[5].Value * 60 + [int]$s.Groups[6].Value + [int]$s.Groups[7].Value / 1000
  }

  # ── 台词 ──
  $lines = [regex]::Matches($body, '(?m)^\d+\.\s+(\d\d):(\d\d)\.(\d\d\d)\s')
  $outOfRange = @()
  foreach ($m in $lines) {
    $v = [int]$m.Groups[1].Value * 60 + [int]$m.Groups[2].Value + [int]$m.Groups[3].Value / 1000
    $inside = $false
    foreach ($s in $shots) {
      $a = [int]$s.Groups[2].Value * 60 + [int]$s.Groups[3].Value + [int]$s.Groups[4].Value / 1000
      $e = [int]$s.Groups[5].Value * 60 + [int]$s.Groups[6].Value + [int]$s.Groups[7].Value / 1000
      if ($v -ge $a -and $v -lt $e) { $inside = $true }
    }
    if (-not $inside) { $outOfRange += $v }
  }

  # ── 新增检查 ──
  $flags = ''
  if ($out -gt 0) { $flags += ' 标签外中文!'; $bad++ }
  if ($outOfRange.Count -gt 0) { $flags += (' 台词越界:' + ($outOfRange -join ',')); $bad++ }
  if ($shots.Count -eq 0) { $flags += ' 无Shot时间码'; $bad++ }

  # 字幕锁是否堆了否定
  $lock = [regex]::Match($body, '(?m)^\[Subtitle lock\][^\r\n]*').Value
  if ($lock -match 'lower third|no translation|no lettering|never displayed|no caption bar') {
    $flags += ' ⚠字幕锁堆否定'; $warn++
  }
  # 台词句数
  if ($lines.Count -gt 4) { $flags += (' ⚠台词' + $lines.Count + '句'); $warn++ }
  # 床戏段缺规则
  if ($body -match 'thrusts? in and out|thrusts? into her|is inserted in her|drives? into her') {
    if ($body -notmatch '\[Target rule\]') { $flags += ' ⚠缺Target rule'; $warn++ }
    if ($body -notmatch '\[Hands rule\]') { $flags += ' ⚠缺Hands rule'; $warn++ }
  }
  # 结尾时间码是否等于声明时长
  $decl = [regex]::Match($body, 'Video generation,\s*(\d+)\s*seconds').Groups[1].Value
  if ($decl -and [math]::Abs($last - [double]$decl) -gt 0.05) {
    $flags += (' [warn]末刀' + $last + 's!=声明' + $decl + 's'); $warn++
  }

  $state = if ($flags -match '!') { 'FAIL' } else { 'OK  ' }
  $color = if ($flags -match '!') { 'Red' } elseif ($flags) { 'Yellow' } else { 'Green' }
  Write-Host ("{0} 段{1,-4}: 刀={2,-2} 末={3,5}s <d>内={4,-3} 外={5,-3}{6}" -f `
    $state, $i, $shots.Count, $last, $inTag, $out, $flags) -ForegroundColor $color
}

Write-Host ''
if ($bad -eq 0 -and $warn -eq 0) {
  Write-Host "全部通过：标签外零中文，刀/时间/台词全部对齐。" -ForegroundColor Green
} elseif ($bad -eq 0) {
  Write-Host ("硬错误 0，警告 {0} 处（见上 ⚠）。" -f $warn) -ForegroundColor Yellow
} else {
  Write-Host ("硬错误 {0} 处，警告 {1} 处。" -f $bad, $warn) -ForegroundColor Red
  exit 1
}
