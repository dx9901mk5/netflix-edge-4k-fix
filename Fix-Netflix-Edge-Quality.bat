@echo off
chcp 65001 >nul
title Netflix Edge Quality Fix
set "SELF=%~f0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$t=[IO.File]::ReadAllText($env:SELF,[Text.Encoding]::UTF8); & ([scriptblock]::Create($t.Substring($t.LastIndexOf('#PS-START#'))))"
if not defined NETFLIX_FIX_TEST pause
exit /b
#PS-START#
# Resets the per-site zoom that Microsoft Edge saved for netflix.com.
# 清除 Microsoft Edge 替 netflix.com 記住的頁面縮放。
# NETFLIX_FIX_TEST: test only. Points to a fake "Microsoft" folder; Edge is not touched.
$test=$env:NETFLIX_FIX_TEST
$root=if($test){$test}else{"$env:LOCALAPPDATA\Microsoft"}
$lang=if($env:NETFLIX_FIX_LANG){$env:NETFLIX_FIX_LANG}else{(Get-UICulture).Name}
$zh=$lang -like 'zh*'
function Say($c,$e){ Write-Host $(if($zh){$c}else{$e}) }
function Get-Edge { Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { !$_.ExecutablePath -or $_.ExecutablePath -match '\\Microsoft\\Edge( Beta)?\\Application\\' } }
$run=@()
if(!$test){
  Say '這會完全關閉 Edge 與 Edge Beta，包含背景程序（未送出的表單內容會遺失），修好後重新開啟原本的分頁。' 'This closes Edge and Edge Beta completely, including background processes (unsent form text is lost), then reopens your tabs.'
  $q=if($zh){'輸入 Y 開始，其他鍵取消'}else{'Type Y to start, anything else to cancel'}
  if((Read-Host $q) -notmatch '^[Yy]$'){ Say '已取消，沒有變更。' 'Cancelled. Nothing was changed.'; return }
  $run=@(Get-Edge | Where-Object { $_.ExecutablePath -and $_.CommandLine -notmatch '--type=' -and $_.CommandLine -notmatch '--no-startup-window' } | Select-Object -ExpandProperty ExecutablePath -Unique)
  foreach($i in 1..6){
    $id=@((Get-Edge).ProcessId); if(!$id){break}
    $w=@(Get-Process -Id $id -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 }); if(!$w){break}
    $w | ForEach-Object { [void]$_.CloseMainWindow() }; Start-Sleep 2
  }
  # Background processes may restart: require two clean checks in a row.
  $zero=0
  foreach($i in 1..10){
    $e=@(Get-Edge)
    if($e.Count){ $zero=0; $e | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue } } else { $zero++ }
    if($zero -ge 2){break}
    Start-Sleep 1
  }
  if($zero -lt 2){ Say 'Edge 關不掉，沒有變更設定。請重新開機後再執行一次。' 'Edge could not be closed. Nothing was changed. Restart Windows and try again.'; return }
  Say 'Edge 已完全關閉。' 'Edge is fully closed.'
}
Add-Type -AssemblyName System.Web.Extensions
$js=New-Object System.Web.Script.Serialization.JavaScriptSerializer; $js.MaxJsonLength=[int]::MaxValue; $js.RecursionLimit=1000
$entry='"(?:www\.)?netflix\.com":\{(?=[^{}]*"zoom_level")[^{}]*\}'
$fixed=0; $failed=0
foreach($n in 'Edge','Edge Beta'){
  foreach($p in @(Get-ChildItem "$root\$n\User Data\*\Preferences" -File -ErrorAction SilentlyContinue)){
    $name="$n / $($p.Directory.Name)"; $tmp="$($p.FullName).netflix-tmp"
    try {
      $a=[IO.File]::ReadAllText($p.FullName,[Text.Encoding]::UTF8)
      if($a -notmatch $entry){ Say "[$name] 沒有儲存 Netflix 縮放，不用修" "[$name] No saved Netflix zoom, nothing to fix"; continue }
      $b=[regex]::Replace($a,"$entry,",''); $b=[regex]::Replace($b,",?$entry",'')
      [void]$js.DeserializeObject($b)   # must still be valid JSON
      # Write a temp file first, then swap. The original becomes the backup.
      [IO.File]::WriteAllText($tmp,$b,(New-Object Text.UTF8Encoding $false))
      [IO.File]::Replace($tmp,$p.FullName,"$($p.FullName).netflix-backup")
      Say "[$name] 已清除 Netflix 的縮放" "[$name] Netflix zoom reset"; $fixed++
    } catch {
      $failed++; Say "[$name] 修復失敗：$($_.Exception.Message)" "[$name] Failed: $($_.Exception.Message)"
    }
  }
}
foreach($x in $run){ Start-Process $x '--restore-last-session' }
Write-Host ''
if($fixed){ Say '完成。播片約 1 分鐘後，按 Ctrl+Shift+Alt+D 看解析度。' 'Done. Play a title for about a minute, then press Ctrl+Shift+Alt+D to see the resolution.' }
elseif(!$failed){ Say '沒有需要修的縮放。如果畫質仍低，就是別的原因。' 'There was no zoom to reset. If quality is still low, the cause is something else.' }
