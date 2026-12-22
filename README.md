# 갤럭시를 AI에게 맡기는 adb 안내서

안드로이드 폰(갤럭시 기준)을 컴퓨터에 연결하고, 클로드 코드(Claude Code)에게 말로 폰 일을 맡기는 방법을 정리한 저장소입니다. 일반 사용자 안내, 설치, 실제로 쓸 수 있는 활용 예시, 클로드 코드 스킬 템플릿까지 한곳에 모았습니다.

## 한 줄 요약

**adb와 scrcpy를 설치하고, 클로드 코드를 설치하고, 폰 박스에 들어 있던 케이블로 한 번 연결합니다.** 그다음부터는 무선으로도 쓸 수 있습니다.

윈도우는 PowerShell에서 `winget install --exact Genymobile.scrcpy` 한 줄이면 scrcpy와 adb가 함께 설치됩니다(윈도우용 scrcpy에 adb가 들어 있다). 맥은 Homebrew로 `android-platform-tools`(adb)와 `scrcpy`를 함께 설치합니다. 명령은 2026-12-21 실제 갤럭시에서 실행해 확인했고, 레시피별 통과·부분·미확인은 [검증 결과](docs/10-실기기-검증-결과.md)에 표시했습니다.

## adb와 scrcpy, 무엇이 다른가

| | adb | scrcpy |
|---|---|---|
| 정체 | 컴퓨터와 폰을 잇는 **통로**(명령 전달) | 그 통로 위에서 폰 화면을 PC 창에 띄우는 **화면 프로그램** |
| 쓰는 주체 | **AI**(클로드 코드가 명령을 보냄) | **사람**(마우스·키보드로 조작) |
| AI 자동화에 필요한가 | 필수 | 선택(지켜보기·막힌 곳 대신 누르기) |

AI가 폰을 다루는 일은 전부 adb로 이루어집니다. 윈도우에서 scrcpy를 권하는 이유는 설치 파일 하나에 adb가 함께 들어 있어 편하기 때문입니다. 자세한 비교는 [원리 문서](docs/01-원리-adb와-scrcpy.md)에 있습니다.

## 준비물

| 준비물 | 설명 |
|---|---|
| 안드로이드 폰 | 갤럭시 기준. 무선 연결은 안드로이드 11 이상 |
| 컴퓨터 | 윈도우 10(1809) 이상 또는 macOS 13 이상 |
| USB 케이블 | **데이터 전송이 되는 케이블.** 노트북에 C 포트가 있으면 C to C, A 포트만 있으면 C to A. 폰 박스에 든 케이블이 가장 확실하다. 처음 연결할 때 권장한다(안드로이드 11 이상은 케이블 없이 무선 페어링으로도 시작할 수 있다) |
| 클로드 코드 | Claude 유료 요금제(Pro 이상) 계정 |

## 문서 순서

| 순서 | 문서 | 내용 |
|---|---|---|
| 1 | [원리: adb와 scrcpy](docs/01-원리-adb와-scrcpy.md) | 통로와 화면의 차이, AI가 폰을 다루는 두 가지 방식, 할 수 없는 일 |
| 2 | [설치: 윈도우](docs/02-설치-윈도우.md) | scrcpy(adb 포함), 클로드 코드, 선택 도구 |
| 2 | [설치: 맥](docs/03-설치-맥.md) | Homebrew로 한 번에 설치 |
| 3 | [연결: USB·무선·원격](docs/04-연결-USB-무선-원격.md) | 개발자 모드, USB 디버깅, 무선 페어링, 밖에서 연결 |
| 4 | [활용 레시피](docs/05-활용-레시피.md) | 사진·파일, 연락·일정, 앱 대신 누르기, 폰 관리 |
| 5 | [자동화: 규칙 파일·스킬·예약 실행](docs/06-자동화-스킬-예약.md) | CLAUDE.md, 스킬 저장, 매일 정해진 시간 실행, MCP |
| 6 | [문제 해결](docs/07-문제해결.md) | 증상별 원인과 조치 |
| 7 | [안전 수칙](docs/08-안전수칙.md) | 결제·개인정보·연결 정리 |
| 참고 | [아이폰은?](docs/09-아이폰은.md) | adb가 없는 아이폰의 대안 |
| 확인 | [실기기 검증 결과](docs/10-실기기-검증-결과.md) | 명령·레시피를 실제 갤럭시에서 실행한 결과표(통과·부분·미확인) |
| 부록 | [명령어 사전과 용어](docs/11-명령어-사전-용어.md) | 자주 쓰는 명령과 용어 정리 |

## 바로 쓰는 파일

| 파일 | 용도 |
|---|---|
| [CLAUDE.md](CLAUDE.md) | 클로드 코드가 이 폴더에서 자동으로 읽는 공통 규칙(결제 금지·전송 전 확인·통화 중 멈춤 등). 고치지 않아도 된다 |
| [templates/CLAUDE.local.md](templates/CLAUDE.local.md) | 폰이 2대 이상일 때 내 폰 시리얼을 적어 두는 개인 파일의 예시. 고치지 말고 맨 위에 `CLAUDE.local.md`로 복사해 쓴다(그 사본만 Git에 안 올라감) |
| [.claude/settings.json](.claude/settings.json) | 윈도우에서 `/sdcard/…` 같은 폰 경로가 깨지지 않게 하는 설정 |
| [.claude/skills/](.claude/skills/) | 클로드 코드 스킬 3종: 연결 점검(`phone-check`), 사진 가져오기(`phone-photos`), 폰 상태 리포트(`phone-report`) |
| [scripts/check-setup.ps1](scripts/check-setup.ps1) | 윈도우 설치 상태 점검 |
| [scripts/check-setup.sh](scripts/check-setup.sh) | 맥·리눅스 설치 상태 점검 |

이 저장소를 받아 그 폴더에서 클로드 코드를 켜면 규칙(`CLAUDE.md`)과 스킬 3종이 바로 적용됩니다. 복사하거나 고칠 파일은 없습니다.

순서는 아래와 같습니다. 각 단계의 자세한 설명은 설치 문서([윈도우](docs/02-설치-윈도우.md), [맥](docs/03-설치-맥.md))와 [연결 문서](docs/04-연결-USB-무선-원격.md)에 있습니다.

1. 도구 설치: adb·scrcpy, 클로드 코드(설치 문서 1~2절). 설치 뒤에는 터미널을 닫고 새로 엽니다.
2. 저장소 받기:

   맥(터미널):

   ```bash
   git clone https://github.com/solid-hwan/galaxy-ai-adb-guide ~/phone-ai
   ```

   윈도우(PowerShell):

   ```powershell
   git clone https://github.com/solid-hwan/galaxy-ai-adb-guide $HOME\phone-ai
   ```

   Git이 없으면 저장소 페이지에서 **Code → Download ZIP**으로 받아 풀고, 안쪽에 생긴 `galaxy-ai-adb-guide-main` 폴더의 이름을 `phone-ai`로 바꿔 홈 폴더(맥 `~`, 윈도우 `C:\Users\내이름`)에 둡니다.
3. 폰 연결: 개발자 모드 → USB 디버깅 → 케이블 연결 → `adb devices -l` 실행 → 폰에 뜬 허용 창에서 「허용」 → `adb devices -l`을 다시 실행해 `device` 확인([연결 문서](docs/04-연결-USB-무선-원격.md) 1~3절).
4. 점검: 맥은 `cd ~/phone-ai` 다음 `bash scripts/check-setup.sh`, 윈도우는 `cd $HOME\phone-ai` 다음 `powershell -ExecutionPolicy Bypass -File scripts\check-setup.ps1`. 마지막 줄이 `[완료]`가 될 때까지 위 단계를 고칩니다.
5. 같은 폴더에서 `claude`를 실행하고 「폰 연결 점검해줘」라고 말합니다. 표가 나오면 「오늘 사진 가져와」로 사진을 PC에 옮겨 봅니다.

## 기준과 출처

- 확인 기준: 갤럭시 S23 Ultra(One UI 9, 안드로이드 17)에서 2026-12-21 실기기 시험, scrcpy 5.0.1(winget)·5.1(GitHub), 2026-12 시점 클로드 코드 공식 설치 문서.
- 참고 자료: 윤자동 『폰으로 하던 일 AI한테 넘기는 법』(2026-12), [scrcpy](https://github.com/Genymobile/scrcpy), [Android 개발자 문서 adb](https://developer.android.com/tools/adb), [클로드 코드 설치 문서](https://code.claude.com/docs/en/setup). 이 저장소 문서는 직접 작성했으며 위 자료의 문장을 옮기지 않았다.
- 메뉴 이름과 위치는 기기·One UI 버전에 따라 다를 수 있다. 안 보이면 설정 맨 위 검색창에 메뉴 이름을 넣는다.

## 라이선스

[MIT 라이선스](LICENSE)입니다. 저작권·라이선스 표시를 남기면 누구나 쓰고, 고치고, 다시 배포할 수 있습니다. scrcpy와 adb 등 함께 쓰는 도구는 각 도구의 라이선스를 따릅니다.
