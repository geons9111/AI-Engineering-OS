# Method Profile Contract

## 1. 목적

AI Engineering OS는 분석 및 개발 방법론을 코어에 고정하지 않는다. 프로젝트가
필요한 방법을 version, path, digest 및 status와 함께 선택한다. 방법론 이름만
기재하고 필요한 절차와 성과물을 만들지 않은 경우 적용했다고 주장하면 안 된다.

## 2. 공통 규칙

- 각 method profile은 목적, trigger, 입력, 절차, 출력, 완료 조건을 정의한다.
- 같은 약어가 여러 뜻을 가질 수 있으면 project profile에서 의미를 고정한다.
- method 결과는 프로젝트 정본을 덮어쓰지 않는다.
- 방법론 변경은 task 결과의 의미를 바꿀 수 있으므로 profile version을 갱신한다.
- 외부 표준의 적합성은 승인된 원문과 증적 없이 주장하지 않는다.

## 3. MECE Profile

복잡한 작업은 분해 전에 축을 선언한다. 기본 후보는 다음과 같다.

`Lifecycle × Domain × Artifact × Verification × Risk × Owner`

축은 프로젝트에 맞게 변경할 수 있지만, 같은 단계에서 분류 기준을 섞지 않는다.
결과에는 누락 가능성과 중복을 확인한 근거를 남긴다. MECE는 완전성을 자동으로
증명하지 않으며, 확인할 수 없는 영역은 `UNKNOWN`으로 유지한다.

## 4. CPS Profile

`CPS`는 최소 두 의미가 있으므로 항상 선택한 의미를 기록한다.

- `Creative Problem Solving`: 목표 발견, 사실 발견, 문제 발견, 아이디어 발산,
  해결책 수렴, 수용안 작성
- `Cyber-Physical System`: 물리, 소프트웨어, 통신, 운영 및 증적의 통합 관점

Creative Problem Solving을 사용할 때 발산 단계와 평가 단계를 분리한다.
Cyber-Physical System을 사용할 때 실제 물리 상태와 시뮬레이션 또는 문서 상태를
혼동하지 않는다.

## 5. USDM Profile

이 OS의 기본 USDM mapping은 다음과 같다.

`GOAL -> REQ -> OBJ -> SPEC -> AC -> TEST -> EVIDENCE`

| 요소 | 규칙 |
| --- | --- |
| `GOAL` | 요구가 달성하려는 상위 목적 |
| `REQ` | 달성할 상위 요구와 rationale |
| `OBJ` | REQ를 만족시키는 기능 또는 행동 단위 |
| `SPEC` | 한 개의 측정·검증 가능한 조건 |
| `AC` | 명확한 pass/fail 수용 기준 |
| `TEST` | AC를 판정하는 승인된 검증 |
| `EVIDENCE` | 실제 결과와 무결성 정보 |

프로젝트가 다른 USDM 표기법을 사용하면 mapping을 profile에 명시하고 전체
traceability에서 일관되게 사용한다. 하나의 `SPEC`에 독립적인 복수 판정 조건을
숨기지 않는다.

## 6. Lifecycle and Compliance Profiles

A-SPICE, ISO, IEC, 사내 개발 규정 또는 다른 compliance framework는 선택형
profile이다. profile에는 최소한 다음이 필요하다.

- 적용 범위와 제외 범위
- 표준 또는 규정의 승인된 문서 ID와 version
- 요구되는 process, role, work product, review 및 evidence
- tailoring과 승인 근거
- 미충족·미확인 항목의 상태

단순히 일반 lifecycle traceability를 수행했다는 이유로 A-SPICE 또는 다른
표준에 준수한다고 표현하면 안 된다.

## 7. Skill Mapping

스킬은 method profile을 구현하거나 도메인 전문 지식을 제공할 수 있다. project
profile은 skill의 trigger와 task kind를 명시한다. 여러 스킬이 같은 영역을
다루면 우선순위보다 먼저 충돌 여부를 확인하고, 충돌을 해소할 승인 근거가 없으면
`CONFLICT`로 중단한다.
