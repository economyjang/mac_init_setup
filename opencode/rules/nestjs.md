# NestJS 개발 규칙

## 적용 범위

- `@nestjs/core`, `nest-cli.json` 등으로 NestJS 프로젝트임을 확인한 경우에만 적용한다.
- 작업 전 대상 모듈의 구조, 네이밍, DTO·Controller·Service·Repository 패턴과 호출 관계를 확인한다.
- 로컬 `AGENTS.md`, 명시적 요구사항, 기존 관례가 충돌하면 더 구체적인 규칙을 우선하고 중요한 차이는 기록한다.
- 가장 작은 올바른 변경을 선택한다. 불필요한 추상화·wrapper·generic base class·의존성을 추가하지 않는다.
- migration, `db push`, schema 동기화, `ConfigModule` 방식은 프로젝트 규칙을 따른다.

## 모듈과 의존성

- 모듈은 기술 계층이 아니라 기능·도메인 단위로 구성한다. 독립적인 도메인이 커질 때 관련 Service·Repository·DTO·타입을 분리한다.
- 규모가 커지면 관례에 따라 `constants`, `types`, `dto`, `services`, `controller`, `repository`, `utils`로 책임을 나누되 파일 수 자체를 목표로 하지 않는다.
- 공유 타입은 `types.ts` 등에 두고, 한 파일에서만 쓰는 타입은 사용 지점 가까이에 둔다. `utils`에는 Nest·DB에 의존하지 않는 순수 로직만 둔다.
- 업무 규칙의 숫자·문자열은 의미 있는 상수로 분리한다. 모듈 간 의존성은 단방향으로 유지하고 `forwardRef()`는 최후의 수단으로 사용한다.
- Provider는 소유 모듈에서만 등록하고 공유 시 export/import한다. 기본적으로 구체적인 Provider를 생성자 주입하며, 여러 구현체나 교체 가능한 외부 경계가 있을 때만 injection token을 사용한다.
- 특별한 이유가 없으면 singleton scope를 사용한다. request·transient scope는 상태 격리와 성능 영향을 확인한 뒤 도입한다.

## Service

- 업무 규칙, 상태 변경, 여러 Repository 호출의 순서와 결과 조합은 Service가 담당한다.
- 파일 수준에는 상수와 순수 helper만 두고 업무 상태·흐름을 전역 변수나 파일 함수에 숨기지 않는다.
- 생성자를 제외한 메소드의 파라미터와 반환 타입을 명시하고 `any`로 우회하지 않는다.
- 복잡한 삼항 연산자와 깊은 중첩을 피하고 `if/else`, Guard Clause, 의미 있는 boolean 변수로 업무 분기를 드러낸다.
- 호출 결과를 조건식 밖에서 받고, public 메소드는 오케스트레이션, private 메소드는 독립적인 검증·변환·외부 연동을 담당하게 한다.
- Service와 외부에서 호출되는 public 메소드에는 실제 계약에 맞는 JSDoc을 작성한다. private 메소드의 문서·주석은 책임이나 예외가 코드만으로 불명확할 때만 추가한다.
- public 메소드는 위쪽에, private helper는 아래쪽에 배치한다. 책임 없는 메소드 분해와 형식적인 호출 깊이 제한은 피한다.

## Controller와 API

- Controller에는 비즈니스 로직, DB 접근, 데이터 조합, 복잡한 조건을 작성하지 않는다. 입력을 받고 Service를 호출한 뒤 결과를 반환한다.
- Body·Param·Query는 DTO와 Pipe로 검증·변환한다. 전역·모듈 Pipe의 `transform`, `whitelist` 등은 프로젝트 계약에 맞춰 일관되게 적용한다.
- 응답 필드 선택·변환은 Service 또는 response mapper에서 처리하고 DB 내부 객체를 Controller까지 노출하지 않는다.
- 각 엔드포인트에 HTTP 메소드 데코레이터를 명시한다. Swagger 사용 시 operation, 성공 상태 코드, 응답 타입과 실제 예외 상태만 문서화한다.
- 파일 응답은 Service가 데이터를 준비하고 Controller가 상태 코드·`Content-Type`·`Content-Disposition`·본문을 반환한다.

## 예외와 검증

- Service 또는 도메인 계층에서 업무 실패를 명확한 예외로 표현하고, Controller에서 예외 응답을 직접 조립하지 않는다.
- `catch`는 의미를 추가하거나 프로젝트 예외로 변환할 때만 사용한다. 예외를 무시하거나 성공처럼 반환하지 않는다.
- 외부 부수 효과 실패를 허용하는 정책은 핵심 결과와 실패 처리를 분리해 구현하고, 무조건 예외를 삼키지 않는다.
- DTO·Pipe 검증과 별개로 Service에서 도메인 불변식을 검증한다. 경계의 문자열·날짜·숫자·식별자는 저장·전달 전에 한 곳에서 정규화한다.
- 에러 메시지와 HTTP 상태 코드는 API 계약으로 취급하고 변경 시 Swagger와 관련 테스트를 함께 확인한다.

## Repository와 Transaction

- Repository는 테이블 또는 aggregate의 데이터 접근만 담당한다. 업무 흐름·도메인 판단·HTTP 예외를 넣지 않는다.
- 필요하지 않은 `BaseRepository<T>`나 범용 CRUD wrapper를 만들지 않는다. 메소드명은 프로젝트 관례를 따르고 새로 정할 때는 의도를 드러낸다.
- 트랜잭션의 시작·종료·실패 처리는 Service가 담당한다. 하나의 업무 단위로 묶을 DB 변경은 하나의 Service 트랜잭션으로 처리한다.
- 트랜잭션 안에서 Repository를 호출할 때 동일한 `tx`를 명시적으로 전달하고, Repository는 기본 client로 우회하지 않는다.
- N+1 쿼리를 피하고 필요한 필드만 조회한다. 대량 목록에는 pagination을 적용한다.

## 테스트 전략

### 범위와 구성

- 프로젝트의 runner와 디렉터리 관례를 따른다. 별도 관례가 없으면 단위 테스트는 `<target>.spec.ts`, E2E는 `test/**/*.e2e-spec.ts`로 둔다.
- 단위 테스트는 하나의 클래스와 직접 협력자에 집중하고, 통합 테스트는 Provider·ORM·외부 경계의 연결을, E2E는 실제 HTTP 계약을 검증한다.
- `Test.createTestingModule()`은 DI token, Module import/export, scope, lifecycle, guard·pipe·interceptor를 검증할 때 사용한다. 해당 의존성이 없는 Service는 직접 생성할 수 있다.
- Controller 단위 테스트는 실제 Controller와 mock Service를 `TestingModule`에 등록해 입력 전달·위임·결과·예외·파일 헤더를 검증한다.
- 단위 테스트에서 실제 DB·Redis·HTTP·queue·SDK를 연결하지 않는다. mock은 직접 의존하는 public 메소드만 제공하고 typed mock 또는 최소 mock factory를 사용한다.
- transaction·lock·retry처럼 callback을 받는 mock은 callback을 실행해 내부 흐름과 전달 인자를 검증한다.

### 시나리오와 비동기

- 테스트는 `Given`, `When`, `Then`으로 준비·행위·검증을 분리하고 테스트 이름은 public method 또는 API 경로를 드러내게 한다.
- 정상·빈 결과·경계값·잘못된 입력·NotFound·Conflict·중복·외부 실패를 업무 계약에 맞춰 선택한다. private 메소드를 직접 테스트하지 않는다.
- Service는 업무 규칙·반환 DTO·상태 변경·Repository 인자를 검증하고, Controller는 위임·반환·예외 전파를 검증한다. Repository는 실제 쿼리 조건·필드·정렬·pagination·transaction 계약을 검증한다.
- side effect 실패가 허용되면 핵심 결과 유지와 후속 처리 계속 여부를 검증한다. retry·lock·batch·scheduler는 시도 횟수와 종료 조건을 검증하되 실제 계약일 때만 순서를 단언한다.
- 반복 입력은 기본값·override를 가진 fixture factory로 만들고, enum·상태·날짜 경계·성공 코드 변형은 `it.each` 등 table test로 묶는다.
- 모든 Promise를 `await`한다. 비동기 예외는 `await expect(action).rejects`, 성공은 `resolves` 또는 결과 변수로 검증한다.

### 시간·외부 계약·E2E

- 현재 시각·시간대·재시도 지연은 고정 시간과 fake timer를 사용하고 종료 시 real timer로 복구한다. mock·spy·열린 연결도 `afterEach`·`afterAll`에서 정리한다.
- 외부 HTTP·결제·파일·메시지·푸시는 URL, method, header, timeout, encoding, payload와 성공·실패·malformed 응답을 계약에 맞춰 검증한다.
- E2E는 `Test.createTestingModule({ imports: [AppModule] })`와 Supertest 등 HTTP client를 사용한다. `main.ts`의 global pipe·filter·interceptor·prefix·serializer가 필요하면 테스트에도 동일하게 적용한다.
- E2E 앱은 보통 `beforeAll`에서 초기화하고 `afterAll`에서 `app.close()`한다. DB·Redis·queue·subscription은 테스트 전용으로 격리하고 정리한다.
- E2E 기대값은 현재 Controller와 API 계약에서 확인한다. 실제 응답과 다른 초기 scaffold를 방치하지 않는다. 열린 handle을 `--forceExit`로 숨기지 않는다.

### 테스트 변경과 실행

- 기능·버그 변경 시 사용자 요청과 프로젝트 정책이 허용하는 범위에서 영향받는 public behavior의 테스트를 추가·갱신한다. 의미 없는 coverage용 테스트는 만들지 않는다.
- 대상 테스트를 먼저 실행한 뒤 전체 단위 테스트와 관련 통합·E2E를 실행한다. 테스트 설정과 runner 옵션은 기존 관례를 따른다.
- lint, type-check, build 등 프로젝트 검증 명령도 변경 범위에 맞춰 실행하고, 실행하지 못한 명령과 이유를 기록한다.

## 변경 후 확인

- Provider 등록·export/import, Controller·Service·Repository 호출 관계와 DTO·Swagger·예외·response mapper·테스트가 같은 API 계약을 가리키는지 확인한다.
- transaction, 외부 side effect, retry, scheduler처럼 실패 영향이 큰 경계는 성공·실패 경로를 모두 확인한다.
- 결과에는 변경 파일, 실행 명령, 통과·실패 결과와 남은 불확실성을 짧게 기록한다.
