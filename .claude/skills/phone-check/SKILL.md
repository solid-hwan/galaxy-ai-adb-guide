---
name: phone-check
description: adb로 연결된 안드로이드 폰의 연결 상태를 점검한다. 「폰 연결 점검」, 「폰 연결됐어?」, 「폰 상태 확인」이라고 하면 쓴다.
---

# 폰 연결 점검

1. `adb devices -l`로 목록을 본다. 상태가 `device`인 줄만 쓸 수 있는 폰이다. 아래 세 경우는 `device` 줄이 하나도 없을 때의 안내다.
   - 비어 있으면: 케이블(데이터 전송용인지), 폰 잠금 해제, USB 디버깅, 윈도우는 삼성 USB 드라이버를 차례로 안내하고 멈춘다.
   - `unauthorized`: 폰 화면의 허용 창을 누르라고 안내하고 멈춘다.
   - `offline`: USB면 케이블을 다시 꽂거나 `adb kill-server` 후 `adb devices`를 다시 실행하라고, 무선이면 폰의 무선 디버깅 화면에 나온 새 포트로 `adb connect IP:포트`를 다시 하라고 안내하고 멈춘다.
   - 목록 전체가 두 줄 이상이면(`offline`·`unauthorized`가 섞여도) `-s` 없는 명령은 실패한다. `device` 줄이 하나면 그 시리얼을, 둘 이상이면 사용자에게 어느 폰인지 묻거나 CLAUDE.local.md에서 이름표에 적어 둔 **시리얼**을 쓴다(이름표 글자를 `-s`에 넣지 않는다. 같은 폰이 USB·무선으로 겹쳐 보이면 USB 시리얼). 정한 `-s 시리얼`을 아래 조회 명령마다 똑같이 붙인다. 쓰지 않은 `offline`·`unauthorized` 줄은 보고에 한 줄로 알린다.
2. 아래를 조회한다(모두 읽기 전용).
   - 모델 `getprop ro.product.model`, 안드로이드 `getprop ro.build.version.release`
   - 배터리 `dumpsys battery`에서 level·temperature(÷10 ℃)·status(2 충전 중, 3 방전, 5 완충)
   - 저장공간 `df -h /data` 마지막 줄
   - 해상도 `wm size`
   - 연결 방식: 기기 이름에 `:`(IP:포트)나 `_adb-tls-connect`가 들어 있으면 무선, 그 밖에는 USB
3. 표로 보고한다: 연결, 모델, 안드로이드, 배터리, 저장공간(남은 용량·사용률), 해상도.
4. 사용률 90% 이상, 배터리 온도 40℃ 이상이면 한 줄로 알린다.

## 지킬 것
- 이 스킬은 조회만 한다. 설정을 바꾸지 않는다.
- 시리얼 번호와 IP는 사용자가 묻지 않으면 보고에 쓰지 않는다.
