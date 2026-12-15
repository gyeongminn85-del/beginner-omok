# 3D 오목

`omokgame`의 인트로·시작 화면과 `beginner-omok`의 3D 보드를 합친 Maven 프로젝트입니다.

## 실행

JDK 21과 Maven이 설치된 환경에서 `pom.xml`이 있는 폴더를 열고 실행합니다. 첫 실행 시 Maven이 JavaFX 등 의존성을 내려받습니다.

```powershell
mvn javafx:run
```

IDE에서는 이 폴더를 Maven 프로젝트로 열고 `src/main/java/beginner/Main.java`를 실행합니다.

Windows에서는 JavaFX SDK가 설치되어 있으면 Maven 다운로드 없이 아래 명령으로 실행할 수 있습니다. 스크립트는 `JAVAFX_HOME` 또는 `C:\java`에서 SDK를 찾습니다. 별도 폴더에 설치했다면 명령 끝에 `-JavaFxLib 'C:\경로\javafx-sdk\lib'`를 추가합니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\run.ps1
```

## 화면 사용

- 시작 화면에서 **함께 시작하기**를 누르면 같은 창에서 2인 대전이 시작됩니다.
- 대전 중 **시작 화면** 버튼을 누르면 현재 판을 끝내고 메뉴로 돌아갑니다. 다시 시작하면 빈 보드가 열립니다.
- **전적 확인**은 기존 전적 창을 엽니다. 전적 조회와 저장에는 MySQL의 `omok_history` 데이터베이스, 기존 `match_records` 테이블, `OMOK_DB_USER` 및 `OMOK_DB_PASSWORD` 환경 변수가 필요합니다. `run.ps1`로 실행할 때는 기본 Maven 캐시의 MySQL 드라이버를 사용합니다.
- **AI 대전**은 난이도 선택창을 열 수 있습니다. AI 플레이는 준비 중입니다.

기존 게임 규칙 테스트는 `mvn test`로 실행합니다.
