# spring-mybatis-board

Spring MVC + MyBatis + Apache Tiles로 만든 게시판 웹 애플리케이션입니다.
`doc/Inosys & Seowoo 화면정의서.pptx`의 요구사항을 단계별로 구현했습니다.

## 주요 기능

### 자유게시판 (`freeBoard`)
- 목록 조회 + 페이징
- 게시글 타입 표시 (자유 / 익명 / QnA)
- 글쓰기 (ajax)
- 상세 조회, 수정, 삭제
- 체크박스로 여러 글 한 번에 삭제 (다중삭제)
- 검색조건으로 검색 (한글 검색 지원)

### 공통코드 관리 (`commonCode`)
- 공통코드 목록 조회
- 코드 그룹 등록, 코드 등록

## 기술 스택

| 구분 | 사용 기술 |
| --- | --- |
| Language | Java 1.7 |
| Framework | Spring Framework 4.2.1 (MVC, JDBC, TX) |
| Persistence | MyBatis 3.3.0, mybatis-spring 1.2.3, Commons DBCP 1.3 |
| View | JSP, Apache Tiles 3.0.5 |
| Database | Oracle XE (ojdbc6 11.2.0.3) |
| Server | Apache Tomcat 7.0 |
| Build | Maven |
| IDE | Eclipse |

## 프로젝트 구조

```
mavenBoard
├── pom.xml
├── src/main/java/ino/web
│   ├── freeBoard
│   │   ├── controller/FreeBoardController.java   # 요청 매핑 (*.ino)
│   │   ├── service/FreeBoardService.java         # SQL 호출
│   │   ├── mapper/freeBoardMapper.xml            # SQL (FREEBOARD 테이블)
│   │   ├── dto/FreeBoardDto.java
│   │   └── common/util/                          # Pagination, StringUtil
│   └── commonCode
│       ├── controller/CommCodeController.java
│       ├── service/CommCodeService.java
│       └── mapper/commCodeMapper.xml             # SQL (CODEM 테이블)
├── src/main/resource
│   ├── spring/context/database-context.xml       # DB 접속 설정
│   ├── spring/inosys-dispatcher.xml              # Spring MVC 설정
│   ├── spring/mybatis/sqlMapConfig.xml
│   ├── spring/tiles/tiles.xml                    # 화면 레이아웃
│   └── DATABASE/mysql.sql                        # 테이블 생성 예시 (MySQL)
├── WebContent
│   ├── index.jsp                                 # main.ino로 이동
│   ├── css/default.css
│   └── WEB-INF
│       ├── web.xml
│       └── view/                                 # freeBoard, commonCode, template JSP
└── doc
    ├── Inosys & Seowoo 화면정의서.pptx            # 요구사항
    └── 풀이과정_가이드.md / .pdf                   # 단계별 구현 과정 정리
```

### 요청 흐름

```
브라우저 (*.ino) → web.xml (DispatcherServlet)
  → Controller → Service → Mapper XML (SQL) → DB
  → Tiles 레이아웃 + JSP 화면
```

## URL

| 주소 | 설명 |
| --- | --- |
| `/main.ino` | 자유게시판 목록 (메인) |
| `/freeBoardInsert.ino` | 글쓰기 화면 |
| `/freeBoardInsertPro.ino` | 글 등록 (POST) |
| `/freeBoardDetail.ino` | 상세 화면 |
| `/freeBoardModify.ino` | 글 수정 (POST) |
| `/freeBoardDelete.ino` | 글 삭제 (POST) |
| `/freeBoardMultiDelete.ino` | 다중삭제 (POST) |
| `/commonCode.ino` | 공통코드 목록 |
| `/commonCodeInsert.ino` | 공통코드 등록 |
| `/commonCodeInsertGroup.ino` | 코드 그룹 등록 |

## 실행 방법

1. **DB 준비**: Oracle XE에 `FREEBOARD`, `CODEM` 테이블을 만듭니다.
2. **DB 계정 설정**: `src/main/resource/spring/context/database-context.xml`에서 `url`, `username`, `password`를 본인 환경에 맞게 바꿉니다.
3. **Eclipse로 가져오기**: File → Import → Existing Maven Projects
4. **Tomcat 7 설정**
   - `server.xml`의 Connector에 `URIEncoding="UTF-8"`을 추가합니다 (GET 방식 한글 검색용).
   - 서버 시작이 느리면 Timeouts의 Start 시간을 늘립니다 (예: 300초).
5. **실행**: 프로젝트를 Tomcat에 올리고 `http://localhost:8081/mavenBoard/main.ino`로 접속합니다.

> `main.ino`가 404라면 Maven 라이브러리가 `WEB-INF/lib`에 배포되지 않은 경우입니다.
> 프로젝트 Properties → Deployment Assembly에 **Maven Dependencies**를 추가하세요.
> 자세한 해결 과정은 [`doc/풀이과정_가이드.md`](doc/풀이과정_가이드.md)에 정리되어 있습니다.
