# 내 폰

폰이 1대뿐이면 이 파일 없이도 됩니다. 폰을 2대 이상 쓰거나 이름표로 부르고 싶을 때, 저장소 폴더에 `CLAUDE.local.md`로 복사해 내 정보로 고쳐 씁니다. 이 파일은 `.gitignore`에 들어 있어 Git에 올라가지 않습니다. 직접 적기 어려우면 클로드 코드에 "내 폰 정보 조회해서 CLAUDE.local.md에 채워줘"라고 말합니다.

- 이름표: 업무폰 → 시리얼: (예: R3C…) — `adb devices -l`의 첫 칸. `-s`에는 이름표가 아니라 이 시리얼을 넣는다
- 모델: (예: SM-S918N) — `adb shell getprop ro.product.model`
- 연결: USB / 무선(IP:포트) / 5555 고정 중 하나
- 화면 해상도: (예: 1080x2340) — `adb shell wm size`
