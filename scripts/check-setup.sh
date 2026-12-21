#!/usr/bin/env bash
# 맥·리눅스 설치 점검: adb, scrcpy, 클로드 코드, Node.js(선택), 연결된 폰
# 실행: bash scripts/check-setup.sh   (조회만 하며 아무것도 바꾸지 않는다)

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
mapfile -t lines < <(adb devices | tail -n +2 | grep -v '^\s*$')
if [ "${#lines[@]}" -eq 0 ]; then
  echo "연결된 폰이 없습니다. 데이터 케이블, 폰 잠금 해제와 허용 창, USB 디버깅 켜짐을 확인하세요."
  exit 1
fi
for line in "${lines[@]}"; do
  serial=$(awk '{print $1}' <<<"$line"); state=$(awk '{print $2}' <<<"$line")
  case "$state" in
    device)
      model=$(adb -s "$serial" shell getprop ro.product.model | tr -d '\r')
      ver=$(adb -s "$serial" shell getprop ro.build.version.release | tr -d '\r')
      kind=USB; [[ "$serial" == *:* ]] && kind=무선
      echo "[OK]   $model / 안드로이드 $ver / $kind 연결" ;;
    unauthorized) echo "[대기] 폰 화면의 「USB 디버깅 허용」 창에서 허용을 누르세요." ;;
    offline) echo "[오류] offline: 케이블을 다시 꽂거나 'adb kill-server' 후 재시도하세요." ;;
    *) echo "[확인] 상태: $state" ;;
  esac
done
