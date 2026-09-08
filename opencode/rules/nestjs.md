# NestJS 모듈 코드 작성 규칙

## 적용 범위와 우선순위

- `@nestjs/core`, `nest-cli.json` 등으로 NestJS 프로젝트임을 확인한 경우에만 이 규칙을 적용한다.
- 코드를 작성하기 전에 해당 모듈의 구조, 기존 네이밍, DTO·Service·Repository 패턴을 먼저 확인한다.
- 프로젝트의 로컬 `AGENTS.md`와 기존 코드 관례가 이 규칙과 충돌하면 기존 프로젝트 관례를 우선하고, 중요한 차이는 작업 결과에 남긴다.
- 필요한 범위보다 높은 추상화, 공통 wrapper, generic base class, 불필요한 의존성을 추가하지 않는다.
- 이 규칙은 migration, `db push`, schema 동기화, `ConfigModule` 사용 방식을 정하지 않는다. 해당 영역은 프로젝트의 명시적 규칙을 따른다.

## 모듈 구조와 추상화

- 모듈은 기능과 도메인 단위로 구성한다. 기술 계층별로 애플리케이션 전체의 Controller·Service를 한곳에 모으지 않는다.
- `type`과 `interface` 선언은 서비스 로직이나 유틸리티 로직 파일에 작성하지 않고, 해당 프로젝트가 정한 위치의 `types.ts`로 분리한다.
- 타입 추상화 수준은 최대한 낮게 유지한다. 구체적인 타입으로 표현할 수 있으면 generic type, base type, 공통 wrapper, 과도한 interface를 만들지 않는다.
- 하나의 모듈에 도메인이 여러 개가 되면 `services/` 디렉토리를 만들고 도메인별 Service를 모은다.
- 모듈 규모가 커지면 프로젝트 관례에 따라 `constants`, `types`, `dto`, `services`, `controller`, `repository`, `utils`로 책임을 분리한다.
- `utils`에는 서비스·DB·Nest 컨텍스트에 의존하지 않는 순수하고 재사용 가능한 로직만 둔다. 도메인 로직은 Service에 둔다.
- 업무 규칙을 나타내는 숫자·문자열 리터럴은 메소드 안에 직접 작성하지 않고 의미 있는 상수로 분리한다.
- 모듈 간 의존성은 단방향으로 유지한다. 순환 의존성을 피하고, `forwardRef()`는 구조 개선으로 해결할 수 없는 경우에만 사용한다.
- Provider는 필요한 모듈에서만 등록하고, 다른 모듈의 Provider를 중복 등록하지 않는다. 공유가 필요하면 소유 모듈에서 export하고 소비 모듈에서 import한다.
- Service와 Repository는 구체적인 클래스를 생성자 주입한다. 여러 구현체가 실제로 필요할 때만 injection token을 도입한다.

## 클래스와 메소드

- Service 클래스 파일 외부에 관련 변수를 선언하지 않는다. 관련 상태와 변수는 Service 클래스 내부 멤버로 이동한다.
- Service 클래스 파일 외부에 관련 함수를 선언하지 않는다. 관련 함수는 Service 클래스 내부 메소드로 이동한다.
- Controller도 클래스 외부에 관련 변수와 함수를 선언하지 않는다.
- 생성자를 제외한 모든 메소드의 파라미터와 반환 타입을 명시한다.
- 삼항 연산자보다 `if/else`를 우선해 분기를 명시적으로 풀어 쓴다. 특히 중첩되거나 업무 규칙이 포함된 삼항 연산자는 사용하지 않는다.
- `if` 조건식 안에서 메소드를 호출하지 않는다. 메소드 호출 결과를 먼저 의미 있는 변수에 저장한 뒤 조건식에서는 그 변수만 사용한다. 비동기 메소드도 `await` 결과를 조건식 밖에서 받는다.
- 여러 판단이 결합된 복합 조건식은 각 판단을 의미 있는 boolean 변수로 분리한 뒤 사용한다.
- 깊은 `if/else` 중첩을 피한다. 실패·예외 조건은 Guard Clause로 먼저 처리해 정상 흐름의 들여쓰기 깊이를 줄인다.
- Service 클래스 자체와 그 안의 모든 public/private 메소드에 JSDoc을 작성한다.
- Service JSDoc에는 한 줄 설명과 실제 동작에 맞는 `@param`, `@returns`, `@throws` 정보를 작성한다.
- Service의 public 메소드는 클래스 위쪽에 배치하고 Controller 엔드포인트 순서와 맞춘다.
- Service의 private 메소드는 클래스 아래쪽에 배치한다.
- 책임이 많은 Service 로직은 public major 메소드가 오케스트레이션을 담당하고, 역할별 private 메소드로 나눈다.
- Service 메소드 호출 깊이는 `public -> private`까지만 허용한다. private 메소드가 다른 private 메소드를 호출하도록 만들지 않는다.
- 위 호출 깊이 규칙은 Service 로직에만 적용하며 Repository에는 적용하지 않는다.
- 메소드를 책임 없이 한 줄 단위로 과도하게 쪼개지 않는다. 독립적인 책임, 조건, 외부 연동, 변환이 있을 때 분리한다.

## Controller

- Controller에는 비즈니스 로직, DB 접근, 데이터 조합, 복잡한 조건 처리를 작성하지 않는다.
- Controller는 입력 DTO·Param·Query를 받고 적절한 Service 메소드를 호출한 뒤 결과를 반환하는 역할만 한다.
- 응답 데이터의 필드 선택과 변환은 Service에서 처리한다. Prisma 객체와 DB 내부 필드를 Controller까지 노출하지 않는다.
- 각 엔드포인트에는 NestJS HTTP 메소드 데코레이터와 Swagger operation 데코레이터를 명시한다.
- 각 엔드포인트에는 성공 응답의 HTTP 상태 코드와 응답 타입을 Swagger 데코레이터로 명시한다.
- 각 엔드포인트에서 실제로 발생할 수 있는 HTTP 예외 상태 코드와 설명을 Swagger 데코레이터로 상세히 명시한다.
- 발생하지 않는 예외 상태 코드를 관례적으로 모두 나열하지 않는다.
- 요청 Body·Query·Param은 DTO와 Pipe를 사용해 검증·변환한다. Controller 안에서 수동 파싱과 검증을 반복하지 않는다.

## Service와 예외 처리

- 업무 규칙, 상태 변경, 여러 Repository 호출의 순서와 결과 조합은 Service가 담당한다.
- Controller에서 예외 응답을 직접 조립하지 않는다. Service 또는 도메인 계층에서 예외를 전달하고 중앙 예외 처리 방식에 맡긴다.
- 예외를 catch한 뒤 무시하거나 성공처럼 반환하지 않는다. 의미를 추가하거나 프로젝트의 예외로 변환할 때만 catch한다.
- 요청 입력은 DTO와 전역 `ValidationPipe`를 기준으로 검증한다. 알 수 없는 필드 제거와 타입 변환 설정은 프로젝트 계약에 맞춰 일관되게 유지한다.
- 요청·응답 타입을 `any`로 우회하지 않는다.

## Transaction과 Repository

- Repository는 테이블별 구체적인 클래스로 작성한다. `BaseRepository<T>`처럼 공통 CRUD 추상화를 만들지 않는다.
- Repository는 해당 테이블에 대한 범용 데이터 접근을 제공한다. 기본 메소드 명칭은 `findById`, `findMany`, `create`, `update`, `delete`를 사용한다.
- Repository에 업무 흐름, 상태 판단, 여러 Repository를 조합하는 로직을 작성하지 않는다.
- Repository는 최대한 raw한 데이터 접근 계층으로 유지한다. 도메인 규칙과 HTTP 예외는 Service에서 처리한다.
- 트랜잭션의 시작·종료·실패 처리는 Service 계층에서 담당한다.
- Repository 내부에서 트랜잭션을 시작·commit·rollback하지 않는다.
- Service가 트랜잭션 안에서 Repository를 호출할 때는 동일한 `tx` 객체를 각 Repository 메소드의 인자로 명시적으로 전달한다.
- Repository는 전달받은 `tx` 객체를 사용해 쿼리를 실행한다. 트랜잭션 안에서 기본 Prisma client로 우회하지 않는다.
- 여러 DB 변경이 하나의 업무 성공·실패로 묶여야 하면 하나의 Service 트랜잭션으로 묶는다.
- 목록 조회는 N+1 쿼리를 만들지 않는다. 필요한 필드만 조회하고, 대량 목록에는 pagination을 고려한다.

## 테스트

- 테스트를 작성할 때는 `given.when.then` 구조로 준비·행위·검증을 명확히 분리한다.
- Service 테스트는 업무 규칙과 결과를 검증하고, Repository 테스트는 데이터 접근 동작을 검증한다.
- 테스트 파일을 새로 만들지 여부는 사용자 요청과 기존 프로젝트 규칙을 따른다.
