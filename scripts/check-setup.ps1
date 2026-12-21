# 윈도우 설치 점검: adb, scrcpy, 클로드 코드, Node.js(선택), 연결된 폰
# 실행: powershell -ExecutionPolicy Bypass -File scripts\check-setup.ps1
# 조회만 하며 아무것도 설치하거나 바꾸지 않는다.

$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Check-Tool($name, $versionArgs, $hint) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) {
        $ver = (& $name @versionArgs 2>&1 | Select-Object -First 1)
        Write-Host ("[OK]   {0,-8} {1}" -f $name, $ver)
        return $true
    } else {
        Write-Host ("[없음] {0,-8} -> {1}" -f $name, $hint)
        return $false
    }
}

Write-Host "== 설치 점검 =="
$adb = Check-Tool 'adb' @('version') 'winget install --exact Genymobile.scrcpy (설치 후 터미널 다시 열기)'
Check-Tool 'scrcpy' @('--version') 'winget install --exact Genymobile.scrcpy' | Out-Null
Check-Tool 'claude' @('--version') 'irm https://claude.ai/install.ps1 | iex' | Out-Null
Check-Tool 'node' @('--version') '(선택) mobile-mcp를 쓸 때만: winget install OpenJS.NodeJS.LTS' | Out-Null

Write-Host ""
Write-Host "== 연결된 폰 =="
if (-not $adb) {
    Write-Host "adb가 없어 폰을 확인할 수 없습니다."
    exit 1
}
$lines = & adb devices | Select-Object -Skip 1 | Where-Object { $_.Trim() -ne '' }
if (-not $lines) {
    Write-Host "연결된 폰이 없습니다. 확인할 것:"
    Write-Host " 1) 데이터 전송이 되는 케이블인지(충전 전용 아닌지)"
    Write-Host " 2) 폰 잠금을 풀고 「USB 디버깅 허용」 창을 눌렀는지"
    Write-Host " 3) 개발자 옵션의 USB 디버깅이 켜져 있는지(회색이면 보안 위험 자동 차단 확인, 회사 관리 폰이면 담당자에게 문의)"
    Write-Host " 4) 그래도 안 되면 삼성 USB 드라이버 설치"
    exit 1
}
foreach ($line in $lines) {
    $parts = $line -split '\s+'
    $serial = $parts[0]; $state = $parts[1]
    switch ($state) {
        'device' {
            $model = (& adb -s $serial shell getprop ro.product.model).Trim()
            $ver = (& adb -s $serial shell getprop ro.build.version.release).Trim()
            $kind = if ($serial -match ':' -or $serial -match '_adb-tls-connect') { '무선' } else { 'USB' }
            Write-Host ("[OK]   {0} / 안드로이드 {1} / {2} 연결 ({3})" -f $model, $ver, $kind, $serial)
        }
        'unauthorized' { Write-Host "[대기] 폰 화면의 「USB 디버깅 허용」 창에서 허용을 누르세요." }
        'offline'      { Write-Host "[오류] offline: 케이블을 다시 꽂거나 'adb kill-server' 후 재시도하세요." }
        default        { Write-Host "[확인] 상태: $state" }
    }
}
