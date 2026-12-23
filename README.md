# 월급날 가계부
개인용 오프라인 우선 가계부 (정적 HTML/JavaScript). 앱에는 예시 금융 데이터가 없습니다.

## 실행
HTTPS 정적 서버에 앱 파일을 그대로 올리거나, 로컬에서 `python -m http.server 8080` 실행 후 http://localhost:8080 접속. 기기마다 IndexedDB에 저장되며 앱을 설치하거나 휴대폰 홈 화면에 추가할 수 있습니다.

## GitHub Pages
앱 파일은 이미 이 저장소의 main 브랜치 루트에 있습니다. Settings → Pages → Deploy from a branch에서 main / (root)를 선택한 후 게시된 HTTPS 주소를 열면 됩니다. 사이트 코드를 공개 저장소에 올리는 경우에도 금융 데이터가 들어간 JSON/CSV 백업 파일은 절대 커밋하지 마세요. 해당 URL에서 자체 IndexedDB 데이터가 저장됩니다. 다른 주소의 기존 기록은 JSON 내보내기 및 복원으로 이동할 수 있습니다.

## Google Drive
1. Google Cloud Console에서 새 프로젝트 생성 및 Google Drive API 활성화.
2. OAuth 동의 화면 구성 (테스트 모드라면 자신의 계정을 테스트 사용자에 추가).
3. 웹 애플리케이션 타입 OAuth Client ID 생성. Authorized JavaScript origins에는 앱의 원본(프로토콜+호스트, 경로 제외)을 추가.
4. 앱의 설정에 Client ID 저장 후 Google 계정 연결. 필요 시 인증 버튼을 모듈 로드 후 한 번 더 클릭.
5. 자동 백업을 켜거나 "지금 백업"으로 JSON 버전 파일 생성. "백업 찾아 복원"으로 이 앱에서 생성한 파일 검색 및 복원.

Google Drive OAuth 토큰은 브라우저 메모리에만 존재하고, 앱 재시작 또는 만료 뒤 다시 연결해야 합니다. 자동 백업은 앱이 열려 있고 온라인/인증 상태일 때만 가능합니다. 앱이 생성한 파일만 접근하도록 drive.file 권한을 사용합니다. 클라이언트 비밀 키는 사용하지 않습니다. Google Drive 파일 및 별도 JSON 백업은 암호화되어 있지 않으므로 공유하지 마세요. 개인용이므로 백업 복원은 동기화/병합이 아니라 교체 방식입니다.
