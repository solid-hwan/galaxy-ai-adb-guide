#!/bin/bash
# 맥·리눅스 설치 점검: adb, scrcpy, 클로드 코드, Node.js(선택), 연결된 폰
# 실행: bash scripts/check-setup.sh   (조회만 하며 아무것도 바꾸지 않는다)
# 맥 기본 bash 3.2에서도 동작하도록 mapfile 등 bash 4 기능을 쓰지 않는다.
# 반복문 안의 adb shell은 </dev/null로 입력을 막는다(막지 않으면 남은 기기 목록을 삼켜 첫 기기만 보인다).

check() {
  local name="$1" hint="$2"; shift 2
  if command -v "$name" >/dev/null 2>&1; then
    printf '[OK]   %-8s %s\n' "$name" "$("$name" "$@" 2>&1 | head -1)"
    return 0
  else
    printf '[없음] %-8s -> %s\n' "$name" "$hint"
    return 1
  fi
}

echo "== 설치 점검 =="
check adb "brew install android-platform-tools" version; adb_ok=$?
check scrcpy "brew install scrcpy" --version
check claude "클로드 코드 설치 문서의 설치 명령 실행" --version
check node "(선택) mobile-mcp를 쓸 때만: brew install node" --version

echo
echo "== 연결된 폰 =="
if [ "$adb_ok" -ne 0 ]; then echo "adb가 없어 폰을 확인할 수 없습니다."; exit 1; fi
found=0
while IFS= read -r line; do
  [ -z "$(echo "$line" | tr -d '[:space:]')" ] && continue
  found=1
  serial=$(echo "$line" | awk '{print $1}'); state=$(echo "$line" | awk '{print $2}')
  case "$state" in
    device)
      model=$(adb -s "$serial" shell getprop ro.product.model </dev/null | tr -d '\r')
      ver=$(adb -s "$serial" shell getprop ro.build.version.release </dev/null | tr -d '\r')
      case "$serial" in *:*|*_adb-tls-connect*) kind=무선 ;; *) kind=USB ;; esac
      echo "[OK]   $model / 안드로이드 $ver / $kind 연결 ($serial)" ;;
    unauthorized) echo "[대기] 폰 화면의 「USB 디버깅 허용」 창에서 허용을 누르세요." ;;
    offline) echo "[오류] offline: 케이블을 다시 꽂거나 'adb kill-server' 후 재시도하세요." ;;
    *) echo "[확인] 상태: $state" ;;
  esac
done <<EOT
$(adb devices | tail -n +2)
EOT
if [ "$found" -eq 0 ]; then
  echo "연결된 폰이 없습니다. 데이터 케이블, 폰 잠금 해제와 허용 창, USB 디버깅 켜짐을 확인하세요."
  exit 1
fi
