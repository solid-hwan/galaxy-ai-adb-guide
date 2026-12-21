---
name: phone-report
description: 폰 배터리·저장공간·큰 폴더·오래 안 쓴 앱을 점검해 리포트를 만든다. 「폰 상태 리포트」, 「폰 용량 점검」, 「안 쓰는 앱 찾아줘」라고 하면 쓴다.
---

# 폰 상태 리포트

1. `adb devices`로 연결을 확인한다.
2. 조회(읽기 전용):
   - 배터리: `dumpsys battery`(level, temperature÷10, status)
   - 저장공간: `df -h /data`
   - 큰 폴더 5개: `adb shell "du -sh /sdcard/* 2>/dev/null | sort -rh | head -5"`
   - 내가 설치한 앱 수: `pm list packages -3 | wc -l`
   - 오래 안 쓴 앱: `dumpsys usagestats`에서 패키지별 마지막 사용 시각, 60일 이상 미사용 목록
3. `logs/YYYY-MM-DD-report.md`에 표로 저장하고 요약을 보고한다.
4. 문제로 보이는 것(저장공간 90% 이상, 배터리 고온, 큰 폴더)을 한 줄씩 짚는다.

## 지킬 것
- 앱 삭제·파일 삭제는 하지 않는다. 후보 목록만 보여 주고, 지울지는 사용자가 정한다.
- 앱별 저장공간 수치는 늦게 갱신될 수 있으니 정리 판단 전 설정 화면 값을 확인하라고 덧붙인다.
- 삼성·통신사 기본 앱은 후보에서 표시만 하고 삭제 권유는 하지 않는다.
