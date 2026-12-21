# 폰 작업 규칙

이 폴더는 안드로이드 폰을 adb로 다루는 작업 폴더다. 이 파일은 저장소에 들어 있는 공통 규칙이라 고치지 않아도 된다. 내 폰 정보(이름표·시리얼·해상도)는 같은 폴더 맨 위에 `CLAUDE.local.md`를 만들어 적는다(예시 `templates/CLAUDE.local.md`를 복사). 맨 위의 `CLAUDE.local.md`는 Git에 올라가지 않는다.

## 폰 찾기
- 작업을 시작할 때 `adb devices -l`로 연결을 확인한다(사람이 없는 예약 실행은 허용 목록에 맞춰 `adb devices`). 상태가 `device`인 줄만 쓸 수 있는 폰이다. `device` 줄이 하나도 없으면(빈 목록, `unauthorized`·`offline`뿐) 멈추고 [문제 해결](docs/07-문제해결.md)의 해당 항목을 안내한다.
- 목록 전체가 한 줄이고 그 줄이 `device`이면 `-s` 없이 실행한다.
- 목록이 두 줄 이상이면(`offline`·`unauthorized`·`emulator-5554`가 섞였거나 같은 폰이 USB와 무선으로 함께 잡혀도) `-s` 없는 명령은 「more than one device」로 실패한다(환경 변수 `ANDROID_SERIAL`로 폰을 정해 둔 예약 실행은 예외). `device` 줄이 하나면 그 시리얼을, 둘 이상이면 `CLAUDE.local.md`에 적힌 시리얼을 쓰거나 사용자에게 어느 폰인지 묻는다(같은 폰이 겹치면 USB 시리얼). 정한 `-s 시리얼`을 그 작업의 모든 adb 명령에 똑같이 붙인다.

## 저장 위치
- 폰에서 가져온 파일: `photos/날짜/`, `files/날짜/`
- 작업 기록: `logs/날짜.md`
- 바꾸기 전 설정 값: `settings_backup.txt`

## 반드시 지킬 것
- 결제·송금·구독 화면은 열지 않는다. 장바구니에 담는 데까지만 하고, 「카트 보기」가 곧바로 주문 화면인 앱(예: 쿠팡이츠)은 「담겼습니다」 표시까지만 확인하고 카트도 열지 않는다.
- 삭제(파일·앱·연락처)는 목록을 보여 주고 확인받은 뒤에만.
- 문자·메신저는 받는 사람과 입력한 내용이 보이는 캡처를 사용자에게 보여 주고, 사용자가 보내라고 한 뒤에만 전송 버튼을 누른다.
- 인증번호·카드 번호·주민번호는 파일에 저장하지 않는다.
- 인증서·은행·보안 인증 앱과 그 파일은 열거나 옮기지 않는다.
- 누르기 직전에는 항상 화면 구조를 다시 읽고, 좌표가 아니라 글자로 버튼을 찾는다. 화면 구조를 읽지 못하는 화면(「could not get idle state」 등)은 캡처를 보고 누르되, 전송·삭제처럼 되돌릴 수 없는 버튼은 캡처를 사용자에게 보여 주고 확인받은 뒤에만 누른다. 결제·송금·구독 버튼은 확인을 받아도 누르지 않는다(사람이 직접 한다).
- 설정을 바꿀 때는 원래 값을 먼저 기록한다.
- 화면을 누르거나 키를 보내기 직전마다 통화 상태를 확인한다. `adb shell "dumpsys telephony.registry | grep mCallState="`의 모든 줄이 `mCallState=0`일 때만 진행한다. 0이 아닌 줄이 있거나 아무 줄도 안 나오면 즉시 멈추고 알린다.
- 카카오톡 등 메신저는 처음 열린 대화방에 바로 입력하지 않는다. 대화방 제목을 확인한 뒤에만 입력한다.
- 문자는 `cmd role get-role-holders android.app.role.SMS`, 전화는 `android.app.role.DIALER`로 기본 앱을 확인하고, 다른 앱을 `-p`로 강제하지 않는다. 캘린더는 기본 앱 지정이 없으므로 사용자가 쓰는 캘린더 앱을 `-p`로 지정한다. 웹 주소는 `-p` 없이 연다.
- 보안 경고(Play 프로텍트 등)는 우회하지 않는다.
- 폰 원본 사진은 지우지 않는다(지우라는 지시가 있을 때만, 컴퓨터 사본 개수 확인 후).

## 환경 메모
- 윈도우 PowerShell에서는 `adb exec-out screencap -p > 파일`을 쓰지 않는다. `adb shell screencap -p /sdcard/s.png` 후 `adb pull`.
- 윈도우의 클로드 코드는 Git Bash로 명령을 실행하는데, Git Bash는 `/sdcard/…`처럼 `/`로 시작하는 인자를 `C:/Program Files/Git/sdcard/…`로 바꿔 버린다. 이 저장소의 `.claude/settings.json`이 `MSYS_NO_PATHCONV=1`로 이 변환을 끈다. 그래도 `adb push`·`adb pull`의 폰 경로가 `C:/`로 바뀌어 실패하면 명령 앞에 `MSYS_NO_PATHCONV=1 `을 붙여 다시 실행한다.
- 사람이 없는 예약 실행은 허용 목록이 `-s` 없는 명령만 허락하므로 `-s`를 붙이지 않는다. 그때는 실행 전에 환경 변수 `ANDROID_SERIAL`로 폰을 정해 둔다.
- 공백이 든 값(문자 내용·제목·`--sort`·파일 이름)은 명령 전체를 바깥 큰따옴표, 값은 안쪽 작은따옴표로 감싼다: `adb shell "am start … --es title '고객사 방문'"`.
- `grep`·`head`·`sort`는 따옴표 안에 넣어 폰에서 실행한다(윈도우에서도 같은 결과): `adb shell "du -sk /sdcard/*/ 2>/dev/null | sort -rn | head -n 5"`. 폰 `sort`는 `-h`가 없다.
- `find /sdcard/ …`처럼 끝에 `/`를 붙인다.
- 문자·통화 기록은 `--where 'date>밀리초'`로 시간을 좁혀 조회한다.
- 원래 값이 `null`인 설정은 되돌릴 때 `settings delete`로 지운다.
- 한글 입력은 인텐트로 미리 채우기 → mobile-mcp(mobilecli `io text`) → 사람이 직접 입력 순서로 시도한다.
