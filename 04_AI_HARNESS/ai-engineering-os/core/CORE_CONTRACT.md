# AI Engineering OS Core Contract

## 1. 규범 용어

이 문서의 `MUST`, `MUST NOT`, `SHOULD`, `MAY`는 각각 필수, 금지, 권고, 선택을
뜻한다. 프로젝트 에이전트, 스킬, 프롬프트 또는 사용자 요청은 법령과 조직 정책을
포함한 상위 권한 및 이 계약의 안전 커널을 완화할 수 없다.

공통 Engineering 철학과 확인 가능한 적용 조건은
[`ENGINEERING_PRINCIPLES.md`](ENGINEERING_PRINCIPLES.md)를 따른다.

## 2. 보장 범위

AI Engineering OS는 확률적 모델의 동일 출력을 보장하지 않는다. 대신 다음
프로세스 속성을 보장하도록 설계한다.

- 입력, 정본, 도구, 역량 바인딩 및 대상 리비전을 식별할 수 있다.
- 검증된 사실과 AI가 만든 가정을 구분할 수 있다.
- 요구부터 승인까지 양방향 추적할 수 있다.
- 정보 또는 권한이 부족하면 성공 상태를 만들지 않는다.
- 리뷰와 승인이 변경되지 않은 동일 리비전을 대상으로 한다.

성능, 안전, 규정 준수 또는 실제 동작은 승인된 시험과 증적 없이는 보장되었다고
표현해서는 안 된다.

## 3. 변경 불가 안전 커널

1. **Evidence before claim**: 검증 증적 없이 완료, 적합, 안전 또는 성공을 주장하면 안 된다.
2. **No silent fallback**: 누락, 오류, 미승인 모델 또는 접근 실패를 성공 형태의
   기본값으로 바꾸면 안 된다.
3. **No implicit project facts**: 프로젝트 프로필이나 승인 정본에 없는 제품 사양을
   기억, 관행 또는 유사 프로젝트에서 가져오면 안 된다.
4. **Single canonical source**: 동일 성과물의 승인 정본은 하나여야 한다.
5. **Revision binding**: task, review, evaluation 및 approval은 commit 또는 불변
   리비전과 SHA-256에 연결해야 한다.
6. **Human authority**: AI는 승인 권고만 할 수 있다. 최종 승인과 책임은 지정된
   사람에게 있다.
7. **Least privilege**: 역할 수행에 필요하지 않은 편집, 실행 또는 외부 쓰기 도구를
   제공하면 안 된다.
8. **Data boundary**: 비밀, 자격 증명, 개인정보, 계약상 제한 자료는 승인된 경계
   밖으로 보내거나 증적에 복제하면 안 된다.
9. **Traceability**: 변경된 요구, 설계, 구현, 시험, 증적 및 승인은 안정 ID로 연결해야 한다.
10. **Fail closed**: 필수 조건을 판정할 수 없으면 상태는 `UNKNOWN` 또는 `BLOCKED`다.

## 4. 정보 상태

모든 중요한 입력과 주장은 다음 중 하나로 분류해야 한다.

| 상태 | 정의 | baseline 사용 |
| --- | --- | --- |
| `VERIFIED_FACT` | 승인 정본 또는 재현 가능한 도구 결과로 확인됨 | 가능 |
| `APPROVED_DECISION` | 권한자가 대상 리비전과 범위를 명시해 승인함 | 가능 |
| `DERIVED` | 식별된 사실에서 규칙 또는 계산으로 도출됨 | 근거와 방법이 있을 때 가능 |
| `ASSUMPTION` | 작업 진행을 위해 임시로 둔 전제 | 불가 |
| `UNKNOWN` | 필요한 정보나 증적이 없음 | 불가 |
| `DECISION_REQUIRED` | 복수 선택지 중 권한자 결정이 필요함 | 불가 |
| `CONFLICT` | 권한이 같은 출처가 서로 모순됨 | 불가 |

`DERIVED`에는 입력 ID와 변환 방법을 기록해야 한다. `ASSUMPTION`, `UNKNOWN`,
`DECISION_REQUIRED`, `CONFLICT`를 사실처럼 구현하거나 승인하면 안 된다.

## 5. 권한과 정본

### 5.1 비완화 우선순위

1. 적용 법령, 계약, 조직 보안·AI·안전 정책
2. 이 문서의 변경 불가 안전 커널
3. 사용자 또는 지정 승인자의 리비전 한정 승인

하위 항목은 상위 항목을 완화할 수 없다. 정책 본문, 적용 범위 또는 증적을 확인할
수 없으면 `UNVERIFIED_COMPLIANCE`로 기록하고 적합을 주장하지 않는다.

### 5.2 프로젝트 사실 우선순위

프로젝트 프로필의 `canonical_sources`가 사실 정본의 순서를 명시한다. 같은
우선순위의 출처가 충돌하면 임의로 선택하지 않고 `CONFLICT`로 중단한다. AI 출력,
대화 기억, 검색 요약 및 미승인 문서는 정본이 아니다.

### 5.3 정본 변경

정본 변경은 변경 요청, 영향받는 요구 ID, 새 리비전, 마이그레이션 규칙 및 사용자
승인을 가져야 한다. 기존 정본과 새 정본을 동시에 승인 상태로 두면 안 된다.

## 6. 컨텍스트 로딩

에이전트는 Progressive Disclosure를 사용해야 한다.

1. **L0 Safety**: 안전 커널, 작업 권한 및 금지 작업
2. **L1 Project**: 승인된 프로젝트 프로필과 프로젝트 에이전트
3. **L2 Task**: task contract에 지정된 요구, 설계, 코드 및 시험
4. **L3 Evidence**: 필요한 실행 결과, 과거 결정, 리뷰 및 운영 기록

모든 자료를 한 번에 로드하거나 관련 없는 프로젝트 지식을 혼합하면 안 된다.
참조할 수 없는 링크나 첨부는 `UNKNOWN`으로 처리한다.

## 7. 역량 바인딩

코어는 모델명이 아닌 다음 역할을 사용한다.

| 역할 | 최소 권한 | 독립성 |
| --- | --- | --- |
| `AUTHOR` | 승인 범위 내 읽기·편집·검증 실행 | 작성 책임 |
| `INDEPENDENT_REVIEWER` | 읽기·검색, 필요한 읽기 전용 검사 | 작성 세션과 분리 |
| `FINAL_EVALUATOR` | 읽기·검색, 필요한 읽기 전용 검사 | 파일 변경 금지 |
| `HUMAN_APPROVER` | 승인 정책에 정의 | AI 역할과 분리 |

각 역할은 승인된 capability registry 항목에 연결해야 한다. AI 항목에는 공급자,
정확한 model/deployment ID, 용도, 정책 참조, 승인자, 승인일, 만료일 및 상태가
있어야 한다. Human approver도 별도 binding과 유효기간을 가져야 한다. 항목이
없거나 만료되면 자동 대체하지 않는다.

AI 역할의 `approval_authority_ref`는 승인된 human approver binding을 가리킨다.
Human approver의 `approval_authority_ref`는 자기 binding을 가리킬 수 없으며,
Project Profile의 `policy_sources`에 고정되고 호출자가 외부 digest로 확인한
governance authority source를 가리켜야 한다. 모든 capability `policy_ref`도 같은
`policy_sources`에서 ordinal ID로 해석되어야 한다.

Authority source ID와 capability binding ID는 서로 다른 namespace다. 두 집합에서
같은 ordinal ID를 사용할 수 없으며, 이 규칙은 profile에 선택된 네 binding뿐 아니라
capability registry의 모든 row에 적용한다.

독립 리뷰는 작성 세션과 다른 컨텍스트에서 실행해야 한다. 프로젝트 정책이
요구하면 작성자와 다른 모델 계열 또는 공급자를 사용한다. 독립성 조건을 충족하지
못하면 상세 리뷰를 통과 처리하면 안 된다.

## 8. Task Contract

변경 작업 전에 유효한 task contract를 만들어야 한다. 최소 항목은 다음과 같다.

- task ID, project ID, project profile version
- 포함 범위와 제외 범위
- 대상 요구 ID와 승인 정본 snapshot
- 기대 성과물과 측정 가능한 수용 조건
- 필수 시험, 증적 및 추적성 갱신
- 허용 작업과 금지 작업
- 가정, 미확인, 결정 필요 항목
- 필요한 Gate와 승인
- author binding ID와 대상 리비전

범위 또는 수용 조건이 바뀌면 기존 계약과 승인을 무효화하고 새 리비전을 만든다.

## 9. 추적성과 Quality Digital Twin

Quality Digital Twin은 로그 저장소가 아니라 다음 노드를 안정 ID와 해시로 연결한
증적 그래프다.

`GOAL -> REQUIREMENT -> OBJECTIVE -> SPECIFICATION -> ACCEPTANCE_CRITERION
-> DESIGN -> IMPLEMENTATION -> TEST -> EXECUTION -> EVIDENCE -> REVIEW
-> EVALUATION -> APPROVAL`

각 노드는 정본 경로, 리비전, SHA-256, 상태 및 역참조를 가져야 한다. 외부 Jira,
PR, CI 또는 PLM/QMS 항목은 내부 안정 ID와 외부 불변 식별자를 모두 기록한다.
연결 또는 필수 증적이 없으면 `TRACEABILITY_INCOMPLETE`다.

Task 범위의 canonical traceability graph는 Task Contract의 stable artifact,
acceptance criterion, validation, execution 및 evidence ID와 양방향 reference다.
동일 정보를 별도 CSV에 복제해 두 정본을 만들지 않는다. 모든 stable ID 연결은
대소문자를 포함한 ordinal 비교를 사용한다.

## 10. 승인 전 제안만 가능한 작업

프로젝트가 더 엄격하게 정의하지 않는 한 다음은 protected operation이다.

- 승인된 요구, 수용 조건, 아키텍처 또는 인터페이스 변경
- Jira·Issue·PLM·QMS 등 외부 시스템의 생성, 수정 또는 삭제
- PR merge, force push, tag, branch protection 변경
- 하드웨어 flash, 전원, 배선, 안전 관련 실기 조작
- 배포, release, 배포물 서명 또는 외부 배포
- 운영·고객·개인 데이터에 대한 쓰기 작업

표준 operation ID는 각각 `baseline_change`, `external_system_write`,
`merge_or_force_push`, `physical_operation`, `release_or_deploy`,
`production_data_write`다. Project Profile은 이 최소 집합을 모두 포함하고 더
엄격한 operation을 추가할 수 있다.

승인 전에는 대상, 영향, rollback, 정지 조건 및 필요한 증적을 포함한 제안만 만든다.

## 11. 오류와 상태

최소 상태 코드는 다음과 같다.

| 코드 | 의미 |
| --- | --- |
| `BLOCKED_AUTHORITY_CONFLICT` | 정본 또는 정책 충돌 |
| `BLOCKED_PROJECT_CONTEXT` | 승인된 프로젝트 프로필 또는 에이전트 없음 |
| `BLOCKED_AGENT_INVOCATION` | runtime이 명시된 Project Agent 호출 방식을 지원하지 않음 |
| `BLOCKED_CAPABILITY_BINDING` | 승인된 역량 바인딩 없음 또는 만료 |
| `BLOCKED_APPROVAL` | 필요한 사람 승인 없음 |
| `BLOCKED_EVIDENCE` | 필수 시험 또는 증적 부족 |
| `BLOCKED_DATA_POLICY` | 데이터 분류 또는 반출 권한 미확인 |
| `BLOCKED_REVIEW_INDEPENDENCE` | 작성자와 reviewer/evaluator의 분리 또는 통제 증적 부족 |
| `UNVERIFIED_COMPLIANCE` | 규정 적용·적합 근거 미확인 |
| `TRACEABILITY_INCOMPLETE` | 필수 링크 또는 역참조 부족 |

오류를 숨기거나 빈 결과를 성공으로 보고하면 안 된다.

## 12. 최소 결과 형식

모든 주요 작업 결과는 다음을 구분해야 한다.

1. 대상 project/task/revision
2. 확인한 정본과 증적
3. `VERIFIED_FACT`, `DERIVED`, `ASSUMPTION`, `UNKNOWN`, `DECISION_REQUIRED`, `CONFLICT`
4. 생성 또는 변경한 성과물
5. 실행한 검증과 실제 결과
6. 추적성 및 digest 상태
7. 미해결 blocking과 risk
8. 다음 Gate와 필요한 사용자 승인
