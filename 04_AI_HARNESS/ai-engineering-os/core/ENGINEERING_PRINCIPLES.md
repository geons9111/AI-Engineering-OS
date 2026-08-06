# Engineering Principles Contract

## 1. 목적

이 문서는 AI Engineering OS의 운영 철학을 검증 가능한 규칙으로 정의한다.
원칙은 특정 산업, 제품, 하드웨어, AI 공급자 또는 개발 도구에 종속되지 않는다.

## 2. 열 가지 공통 원칙

| 원칙 | 필수 행동 | 확인 가능한 결과 |
| --- | --- | --- |
| Engineering Before AI | AI 도입보다 문제, 목적, 제약, 수용 조건을 먼저 정의한다. | task contract에 목적·scope·AC가 존재한다. |
| Repository First | 요구, ADR, 설계, review, 시험, 교훈을 version 관리 가능한 정본으로 둔다. | canonical path, revision, hash가 등록된다. |
| Knowledge First | 지식을 생성·저장·공유·적용·개선하는 cycle로 관리한다. | source와 변경 이력이 추적된다. |
| Operations First | 설계 단계부터 관측, 진단, 복구, 보존, 폐기와 운영 책임을 고려한다. | 운영 AC, evidence, rollback 조건이 있다. |
| Quality by Design | 품질을 최종 검사에만 의존하지 않고 요구부터 운영까지 만든다. | AC별 test와 evidence가 연결된다. |
| Harness Engineering | 모델보다 context, 제약, tool, feedback, evidence 환경을 설계한다. | profile, schema, validator, Gate가 존재한다. |
| Continuous Engineering | 변경과 운영 feedback을 정본·시험·교훈으로 환류한다. | change ID와 새 revision이 연결된다. |
| AI-native Collaboration | AI의 역할과 한계를 처음부터 process와 RACI에 포함한다. | capability binding과 권한 경계가 있다. |
| Open and Replaceable Interfaces | 공급자와 도구를 교체 가능한 capability와 contract로 감싼다. | provider 고유 값은 binding 또는 adapter에만 있다. |
| Human-centered Accountability | 판단 근거를 공개하고 최종 승인과 책임을 사람에게 둔다. | 보호된 human approval attestation이 있다. |

원칙 이름만 선언하고 확인 가능한 결과가 없으면 적용된 것으로 간주하지 않는다.

## 3. 다섯 개 Architecture Layer

```mermaid
flowchart TD
    H[Harness Layer] --> K[Knowledge Layer]
    K --> P[Process Layer]
    P --> Q[Quality Layer]
    Q --> O[Operations Layer]
    O -->|feedback| K
    O -->|change request| P
```

| Layer | 책임 |
| --- | --- |
| Harness | role, context, constraint, tool, runtime composition |
| Knowledge | canonical source, ADR, lesson, revision, conflict resolution |
| Process | lifecycle, task contract, change control, RACI |
| Quality | AC, test, evidence, independent review, evaluation |
| Operations | observability, incident, recovery, retention, feedback |

Layer 간 데이터와 책임은 안정 ID로 연결한다. Shared Knowledge Base는 단순 공유
폴더가 아니다. 정본 우선순위, version, 충돌 처리, 접근 정책이 없는 경우
`BLOCKED_AUTHORITY_CONFLICT`로 중단한다.

## 4. Engineering Values

Safety First, Transparency, Accountability, Continuous Improvement,
Respect for Knowledge, Collaboration, Sustainability를 의사결정 기준으로 사용한다.
이 값들은 정량 요구를 대신하지 않으며, trade-off가 있으면 ADR에 선택지, 근거,
영향, 승인자를 기록한다.

## 5. Operations Feedback

운영 feedback에는 source, owner, 발생 시각, 영향, 관련 요구, 재현 evidence,
처리 상태가 필요하다. AI가 운영 데이터를 직접 baseline으로 승격하면 안 된다.
권한자가 검토한 change request를 거쳐 요구·설계·시험에 반영한다.

## 6. 성숙도와 자율성 주장

AI maturity, autonomy 또는 symbiosis는 추상적인 단계명만으로 주장하지 않는다.
프로젝트가 automation coverage, human override, defect escape, evidence coverage,
rollback success 등 측정 지표와 threshold를 승인한 경우에만 평가한다.

