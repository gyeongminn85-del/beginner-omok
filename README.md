# 3D 오목

`omokgame`의 인트로·시작 화면과 `beginner-omok`의 3D 보드를 합친 Maven 프로젝트입니다. 이 문서는 Windows와 VS Code를 기준으로 합니다.

## 1. 저장소 클론

Git, JDK 25, Maven, VS Code를 준비합니다. 전적을 저장하려면 각자 PC에 [MySQL Community Server](https://dev.mysql.com/downloads/mysql/)도 설치하고 실행합니다.

```powershell
git clone https://github.com/gyeongminn85-del/beginner-omok.git
cd beginner-omok
```

## 2. MySQL 전적 DB 만들기

MySQL은 기본 포트 `3306`으로 실행합니다. MySQL Workbench에서 관리자 계정으로 접속하거나 PowerShell에서 `mysql -u root -p`를 실행하고, MySQL 설치 때 정한 관리자 비밀번호를 입력합니다. 접속한 뒤 아래 SQL을 실행합니다.

```sql
CREATE DATABASE IF NOT EXISTS omok_history CHARACTER SET utf8mb4;
USE omok_history;

CREATE TABLE IF NOT EXISTS match_records (
    match_id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    played_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    winner_player TINYINT NOT NULL,
    winner_color ENUM('BLACK', 'WHITE') NULL,
    duration_seconds INT NOT NULL,
    move_count INT NOT NULL
);
```

오목에 사용할 MySQL 계정에 전적 테이블의 조회·추가 권한이 이미 있다면 그 계정을 그대로 사용하고 3단계로 넘어갑니다. 전용 계정을 만들려면 아래의 `YOUR_OWN_PASSWORD`를 **각자 정한 비밀번호**로 바꿔 MySQL에서 실행합니다.

```sql
CREATE USER 'omok_app'@'localhost' IDENTIFIED BY 'YOUR_OWN_PASSWORD';
GRANT SELECT, INSERT ON omok_history.match_records TO 'omok_app'@'localhost';
```

`omok_app` 계정을 이미 만든 경우에는 `CREATE USER`를 건너뛰고 현재 비밀번호를 사용합니다. 오목은 `localhost:3306/omok_history`에 연결하므로 전적은 팀원 각자의 PC에 저장됩니다.

## 3. DB 환경 변수를 한 번만 등록

Windows PowerShell에서 아래 명령을 한 번 실행합니다. 입력창에는 **오목에 사용할 MySQL 사용자명과 비밀번호**를 입력합니다. 위에서 전용 계정을 만들었다면 사용자명은 `omok_app`입니다.

```powershell
$db = Get-Credential -Message '오목에 사용할 MySQL 사용자명과 비밀번호를 입력하세요'
if ($db) {
    [Environment]::SetEnvironmentVariable('OMOK_DB_USER', $db.UserName, 'User')
    [Environment]::SetEnvironmentVariable('OMOK_DB_PASSWORD', $db.GetNetworkCredential().Password, 'User')
}
```

두 값은 이 PC의 Windows 사용자 환경 변수에 저장됩니다. 이미 VS Code가 열려 있다면 모든 VS Code 창을 닫고 다시 엽니다. 이후에는 실행할 때마다 비밀번호를 입력할 필요가 없습니다. 계정이나 비밀번호를 바꿨을 때만 이 명령을 다시 실행하세요. 실제 비밀번호는 소스 코드나 GitHub에 올리지 않습니다.

## 4. VS Code에서 실행

VS Code에서 **파일 → 폴더 열기**를 선택하고 `pom.xml`이 있는 `beginner-omok` 폴더를 엽니다. **터미널 → 새 터미널**을 연 뒤 아래 명령을 실행합니다. `mvn -version`의 `Java version`에서 Maven이 JDK 25를 사용하는지 확인할 수 있습니다.

```powershell
mvn -version
mvn javafx:run
```

첫 실행에서 Maven이 JavaFX와 MySQL 드라이버를 내려받습니다. 전적 저장을 확인하려면 **함께 시작하기**로 한 판을 끝내고 **전적 확인**을 엽니다. 게임이 끝나야 결과가 저장됩니다.

### JavaFX SDK로 실행

Windows에 JavaFX SDK가 설치되어 있으면 아래 스크립트로도 실행할 수 있습니다. 스크립트는 `JAVAFX_HOME` 또는 `C:\java`에서 SDK를 찾습니다. 별도 폴더에 설치했다면 명령 끝에 `-JavaFxLib 'C:\경로\javafx-sdk\lib'`를 추가합니다. 이 방식에서 전적을 사용하려면 기본 Maven 캐시에 MySQL 드라이버가 있어야 합니다.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\run.ps1
```

## 화면 사용

- 시작 화면에서 **함께 시작하기**를 누르면 같은 창에서 2인 대전이 시작됩니다.
- 대전 중 **시작 화면** 버튼을 누르면 현재 판을 끝내고 메뉴로 돌아갑니다. 다시 시작하면 빈 보드가 열립니다.
- **전적 확인**은 MySQL에 저장된 경기 목록을 엽니다. 2인 대전 자체는 DB 설정 없이도 시작할 수 있습니다.
- **AI 대전**은 난이도 선택창을 열 수 있습니다. AI 플레이는 준비 중입니다.

기존 게임 규칙 테스트는 `mvn test`로 실행합니다.
