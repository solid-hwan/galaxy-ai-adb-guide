# 윈도우 설치 점검: adb, 클로드 코드(필수), scrcpy·Node.js(선택), 연결된 폰
# 실행: powershell -ExecutionPolicy Bypass -File scripts\check-setup.ps1
# 조회만 하며 아무것도 설치하거나 바꾸지 않는다.
# 끝 줄이 [완료]이고 종료 코드 0이면 준비가 끝난 것이다. 하나라도 빠지면 종료 코드 1.

$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

function Check-Tool($name, $versionArgs, $required, $hint) {
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if (-not $cmd) {
        if ($required) {
            Write-Host ("[없음] {0,-8} -> {1}" -f $name, $hint)
            return $false
        }
        Write-Host ("[선택] {0,-8} 없음(없어도 됨) -> {1}" -f $name, $hint)
        return $true
    }
    $global:LASTEXITCODE = 0
    $all = @(& $name @versionArgs 2>&1)
    $rc = $LASTEXITCODE
    $out = if ($all.Count -gt 0) { [string]$all[0] } else { '' }
    if ($rc -ne 0) {
        Write-Host ("[오류] {0,-8} 설치는 됐지만 실행 실패: {1}" -f $name, $out)
        return (-not $required)
    }
    Write-Host ("[OK]   {0,-8} {1}" -f $name, $out)
    return $true
}

$fail = $false
Write-Host "== 설치 점검 =="
$adb = Check-Tool 'adb' @('version') $true 'winget install --exact Genymobile.scrcpy (설치 후 터미널 다시 열기)'
if (-not $adb) { $fail = $true }
if (-not (Check-Tool 'claude' @('--version') $true 'irm https://claude.ai/install.ps1 | iex (설치 후 PowerShell 다시 열기)')) { $fail = $true }
Check-Tool 'scrcpy' @('--version') $false '폰 화면을 PC에 띄울 때: winget install --exact Genymobile.scrcpy' | Out-Null
Check-Tool 'node' @('--version') $false 'mobile-mcp를 쓸 때만: winget install OpenJS.NodeJS.LTS' | Out-Null

Write-Host ""
Write-Host "== 연결된 폰 =="
$ready = 0
$total = 0
if (-not $adb) {
    Write-Host "adb가 없어 폰을 확인할 수 없습니다."
} else {
    $lines = @(& adb devices | Select-Object -Skip 1 | Where-Object { $_.Trim() -ne '' })
    $total = $lines.Count
    if ($lines.Count -eq 0) {
        Write-Host "연결된 폰이 없습니다. 확인할 것:"
        Write-Host " 1) 데이터 전송이 되는 케이블인지(충전 전용 아닌지)"
        Write-Host " 2) 폰 잠금을 풀고 「USB 디버깅 허용」 창을 눌렀는지"
        Write-Host " 3) 개발자 옵션의 USB 디버깅이 켜져 있는지(회색이면 보안 위험 자동 차단 확인, 회사 관리 폰이면 담당자에게 문의)"
        Write-Host " 4) 그래도 안 되면 삼성 USB 드라이버 설치"
    }
    foreach ($line in $lines) {
        $parts = $line.Trim() -split '\s+'
        $serial = $parts[0]; $state = $parts[1]
        $kind = if ($serial -match ':' -or $serial -match '_adb-tls-connect') { '무선' } else { 'USB' }
        switch ($state) {
            'device' {
                $model = ''; $ver = ''
                $m = & adb -s $serial shell getprop ro.product.model
                $v = & adb -s $serial shell getprop ro.build.version.release
                if ($m) { $model = ([string]$m).Trim() }
                if ($v) { $ver = ([string]$v).Trim() }
                if ($model -eq '' -or $ver -eq '') {
                    Write-Host ("[오류] {0} 연결 ({1}): 목록에는 있지만 조회가 안 됩니다. 연결을 다시 하세요." -f $kind, $serial)
                } else {
                    $ready++
                    Write-Host ("[OK]   {0} / 안드로이드 {1} / {2} 연결 ({3})" -f $model, $ver, $kind, $serial)
                }
            }
            'unauthorized' { Write-Host ("[대기] {0} 연결 ({1}): 폰 화면의 「USB 디버깅 허용」 창에서 허용을 누른 뒤 다시 실행하세요." -f $kind, $serial) }
            'offline' {
                if ($kind -eq '무선') {
                    Write-Host ("[오류] 무선 연결 ({0}) offline: 같은 와이파이인지, 무선 디버깅이 켜져 있는지 보고, 무선 디버깅 화면의 새 주소로 'adb connect IP:포트'를 다시 하세요." -f $serial)
                } else {
                    Write-Host ("[오류] USB 연결 ({0}) offline: 케이블을 다시 꽂거나 'adb kill-server' 후 다시 실행하세요." -f $serial)
                }
            }
            default { Write-Host ("[확인] {0} 연결 ({1}) 상태: {2}" -f $kind, $serial, $state) }
        }
    }
}

Write-Host ""
if ($ready -eq 0) { $fail = $true }
if ($fail) {
    Write-Host "[미완료] 위의 [없음]·[오류]·[대기] 줄을 해결한 뒤 다시 실행하세요."
    exit 1
}
if ($total -ge 2) {
    Write-Host ("[안내] 목록이 {0}줄입니다(같은 폰이 USB와 무선으로 겹쳐 보여도 2줄). 이때 -s 없이 치는 adb 명령은 「more than one device」로 실패하므로 -s 시리얼을 붙입니다(ANDROID_SERIAL을 정해 두면 예외). 클로드 코드는 규칙에 따라 시리얼을 붙이며, 폰이 2대 이상이면 CLAUDE.local.md에 시리얼을 적어 두면 편합니다." -f $total)
}
Write-Host "[완료] 준비됐습니다. 이 폴더에서 claude를 실행하고 「폰 연결 점검해줘」라고 말해 보세요."
exit 0
