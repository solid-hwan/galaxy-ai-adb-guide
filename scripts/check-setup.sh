#!/bin/bash
# 맥·리눅스 설치 점검: adb, 클로드 코드(필수), scrcpy·Node.js(선택), 연결된 폰
# 실행: bash scripts/check-setup.sh   (조회만 하며 아무것도 바꾸지 않는다)
# 끝 줄이 [완료]이고 종료 코드 0이면 준비가 끝난 것이다. 하나라도 빠지면 종료 코드 1.
# 맥 기본 bash 3.2에서도 동작하도록 mapfile 등 bash 4 기능을 쓰지 않는다.
# 반복문 안의 adb shell은 </dev/null로 입력을 막는다(막지 않으면 남은 기기 목록을 삼켜 첫 기기만 보인다).

# check 이름 필수여부(필수|선택) 안내 버전옵션...
check() {
  local name="$1" need="$2" hint="$3"; shift 3
  if ! command -v "$name" >/dev/null 2>&1; then
    if [ "$need" = 필수 ]; then
      printf '[없음] %-8s -> %s\n' "$name" "$hint"; return 1
    fi
    printf '[선택] %-8s 없음(없어도 됨) -> %s\n' "$name" "$hint"; return 0
  fi
  local out rc
  out=$("$name" "$@" 2>&1); rc=$?
  if [ "$rc" -ne 0 ]; then
    printf '[오류] %-8s 설치는 됐지만 실행 실패: %s\n' "$name" "$(echo "$out" | head -1)"
    [ "$need" = 필수 ] && return 1 || return 0
  fi
  printf '[OK]   %-8s %s\n' "$name" "$(echo "$out" | head -1)"
  return 0
}

fail=0
echo "== 설치 점검 =="
check adb 필수 "brew install android-platform-tools" version; adb_ok=$?
[ "$adb_ok" -ne 0 ] && fail=1
check claude 필수 "클로드 코드 설치 문서의 설치 명령 실행 후 터미널을 새로 열기" --version || fail=1
check scrcpy 선택 "폰 화면을 PC에 띄울 때: brew install scrcpy" --version
check node 선택 "mobile-mcp를 쓸 때만: brew install node" --version

echo
echo "== 연결된 폰 =="
ready=0
total=0
if [ "$adb_ok" -ne 0 ]; then
  echo "adb가 없어 폰을 확인할 수 없습니다."
else
  found=0
  while IFS= read -r line; do
    [ -z "$(echo "$line" | tr -d '[:space:]')" ] && continue
    found=1
    total=$((total + 1))
    serial=$(echo "$line" | awk '{print $1}'); state=$(echo "$line" | awk '{print $2}')
    case "$serial" in *:*|*_adb-tls-connect*) kind=무선 ;; *) kind=USB ;; esac
    case "$state" in
      device)
        model=$(adb -s "$serial" shell getprop ro.product.model </dev/null 2>/dev/null | tr -d '\r')
        ver=$(adb -s "$serial" shell getprop ro.build.version.release </dev/null 2>/dev/null | tr -d '\r')
        if [ -z "$model" ] || [ -z "$ver" ]; then
          echo "[오류] $kind 연결 ($serial): 목록에는 있지만 조회가 안 됩니다. 연결을 다시 하세요."
        else
          ready=$((ready + 1))
          echo "[OK]   $model / 안드로이드 $ver / $kind 연결 ($serial)"
        fi ;;
      unauthorized) echo "[대기] $kind 연결 ($serial): 폰 화면의 「USB 디버깅 허용」 창에서 허용을 누른 뒤 다시 실행하세요." ;;
      offline)
        if [ "$kind" = 무선 ]; then
          echo "[오류] 무선 연결 ($serial) offline: 같은 와이파이인지, 무선 디버깅이 켜져 있는지 보고, 무선 디버깅 화면의 새 주소로 'adb connect IP:포트'를 다시 하세요."
        else
          echo "[오류] USB 연결 ($serial) offline: 케이블을 다시 꽂거나 'adb kill-server' 후 다시 실행하세요."
        fi ;;
      *) echo "[확인] $kind 연결 ($serial) 상태: $state" ;;
    esac
  done <<EOT
$(adb devices | tail -n +2)
EOT
  if [ "$found" -eq 0 ]; then
    echo "연결된 폰이 없습니다. 데이터 케이블, 폰 잠금 해제와 허용 창, USB 디버깅 켜짐을 확인하세요."
  fi
fi

echo
if [ "$ready" -eq 0 ]; then fail=1; fi
if [ "$fail" -ne 0 ]; then
  echo "[미완료] 위의 [없음]·[오류]·[대기] 줄을 해결한 뒤 다시 실행하세요."
  exit 1
fi
if [ "$total" -ge 2 ]; then
  echo "[안내] 목록이 ${total}줄입니다(같은 폰이 USB와 무선으로 겹쳐 보여도 2줄). 이때 -s 없이 치는 adb 명령은 「more than one device」로 실패하므로 -s 시리얼을 붙입니다(ANDROID_SERIAL을 정해 두면 예외). 클로드 코드는 규칙에 따라 시리얼을 붙이며, 폰이 2대 이상이면 CLAUDE.local.md에 시리얼을 적어 두면 편합니다."
fi
echo "[완료] 준비됐습니다. 이 폴더에서 claude를 실행하고 「폰 연결 점검해줘」라고 말해 보세요."
exit 0
