# Project Adapter Contract

## 1. 목적

프로젝트 어댑터는 공통 AI Engineering OS와 개별 개발 내용을 연결한다. 코어가
제품 정보를 갖지 않도록 하고, 각 프로젝트의 사양, 도구, 도메인 스킬 및 승인
정본을 독립적으로 버전 관리하는 것이 목적이다.

## 2. 적용 시 표준 구성

다음은 향후 개발 리포지토리에 적용할 목표 구조다. 현재 리포지토리 밖에는 아직
생성하지 않는다.

```text
project/
├── .ai-engineering/
│   ├── project-profile.json
│   ├── task-contracts/
│   ├── review-proposals/
│   └── traceability/
├── .github/
│   └── agents/
│       └── <project-id>-engineering.agent.md
├── AGENTS.md
└── <existing project sources>
```

`project-profile.json`은 기계 판정용 정본이고 프로젝트 에이전트는 작업 행동과
도메인 설명을 제공한다. 요구, 설계 또는 시험 정본을 프로필 안에 복제하지 않고
경로와 승인 리비전으로 참조한다.

## 3. 필수 분리

| 공통 코어에 둠 | 프로젝트 어댑터에 둠 |
| --- | --- |
| 사실 상태, fail-closed, 승인 Gate | 제품·고객·보드·클라우드·언어·프레임워크 |
| 역량 역할과 독립 리뷰 조건 | 프로젝트별 agent ID와 skill ID |
| 추적성 및 digest 규칙 | 요구 ID 형식과 정본 경로 |
| protected operation 기본값 | 추가 승인 작업과 실기 경계 |
| 보안 최소 원칙 | 실제 데이터 분류와 조직 정책 참조 |
| 5영역 100점 rubric | 프로젝트별 가중 없는 추가 체크 |

프로젝트 어댑터는 안전 커널을 삭제하거나 95점 기준을 낮추거나 AI에 최종 승인권을
줄 수 없다. 더 엄격한 조건은 추가할 수 있다.

## 4. 명시적 합성

현재의 AI 제품들이 에이전트 프로필 간 상속을 일관되게 보장한다고 가정하지 않는다.
다음 순서로 합성한다.

1. 오케스트레이터가 `.ai-engineering/project-profile.json`을 찾는다.
2. JSON schema, `status`, `core.version`, 외부 pin과 일치하는
   `core.manifest_sha256`을 확인한다.
3. `project_agent.id`, profile digest와 실제 에이전트 프로필을 일치시킨다.
4. task에 필요한 `canonical_sources`와 `skill_refs`만 로드한다.
5. `inline-profile`은 고정된 profile을 bounded context로 읽고, `manual-selection`은
   사용자 선택을 요구한다. `verified-subagent`만 실제 호출 시험 evidence를 확인한
   뒤 Project Agent를 호출한다. 선택한 mode를 runtime이 지원하지 않으면
   `BLOCKED_AGENT_INVOCATION`으로 중단한다.
6. 오케스트레이터가 공통 task contract, 추적성 및 Gate를 적용한다.

프로젝트 에이전트를 찾지 못하거나 profile과 ID가 다르면 도메인 값을 추정하지
않고 `BLOCKED_PROJECT_CONTEXT`를 반환한다.

## 5. Project Profile 필수 항목

- schema, project 및 profile version
- profile status와 보호된 control plane의 외부 `approval_ref`
- 고정된 core version과 manifest SHA-256
- 프로젝트 에이전트 ID, portable contract, runtime binding 및 각 digest
- 정본 목록, 우선순위, 승인 리비전 및 digest
- 요구 ID 패턴과 성과물 위치
- 적용 방법론 및 compliance profile
- 승인된 skill reference와 digest
- protected operation과 필수 Gate
- 필수 시험, 증적 및 보존 정책
- 고정된 capability registry, 네 역할의 binding ID 및 human approver의 외부
  governance authority source

경로가 존재한다는 사실만으로 승인된 정본으로 취급하지 않는다. 상태와 리비전이
필요하다.

## 6. 개별 스킬 참조

도메인 지식은 project agent 본문에 모두 복제하지 않고 Project Profile의
`skill_refs`로 참조한다. 별도 중복 registry를 만들지 않는다. 각 스킬에는 다음이
필요하다.

- 전역적으로 충돌하지 않는 skill ID
- version과 SHA-256
- 적용 task와 trigger
- project-local canonical snapshot 경로
- 데이터 분류, 하나 이상의 구체적 사용 제한 및 policy reference
- 상태, 승인 binding, 승인일 및 만료일

스킬은 분석 방법이나 도메인 지식을 추가할 수 있지만 프로젝트 정본의 사실을
덮어쓸 수 없다. 스킬 내용이 정본과 충돌하면 `CONFLICT`로 보고한다.

## 7. 프로젝트 간 격리

- 한 task contract에는 기본적으로 하나의 `project_id`만 허용한다.
- 복수 프로젝트 작업은 각 프로젝트의 별도 contract와 명시적인 integration
  contract를 사용한다.
- 프로젝트 A의 대화 이력, 코드, 결정 또는 스킬을 프로젝트 B에 자동 적용하지 않는다.
- 공통화할 내용은 검토 후 새 OS 또는 skill 릴리스로 승격한다.
- 고객 또는 조직별 비공개 내용을 공통 코어에 포함하지 않는다.

## 8. 버전과 업그레이드

개발 프로젝트는 변경 가능한 OS 브랜치를 직접 참조하면 안 된다. 승인된 release의
version과 manifest SHA-256을 고정한다. 업그레이드는 다음 절차를 따른다.

`approved` profile과 승인된 core는 `-draft` version을 사용할 수 없다. Approval
record ID는 review 전에 예약해 profile의 `approval_ref`로 고정하며, 승인 record는
profile 밖의 보호된 control plane에서 exact profile digest를 대상으로 발행한다.

1. 기존·신규 코어의 규범 diff 작성
2. 영향받는 프로젝트 규칙, task, evidence 및 tool 확인
3. 프로젝트 프로필 version 갱신
4. 독립 상세 리뷰 95점 이상과 blocking 0건
5. 읽기 전용 최종 평가 95점 이상
6. 사용자 승인 후 새 digest 활성화

업그레이드 전 생성된 승인 기록은 기존 코어에 계속 묶이며 소급 변경하지 않는다.

## 9. Review·Approval Control Plane

`AUTHOR`가 review 또는 human approval의 권위 있는 기록을 작성·수정할 수 있으면
안 된다. Project Profile은 다음을 명시해야 한다.

- author write가 차단된 review store와 approval store
- branch protection, 별도 service 또는 append-only ledger 등 enforcement 방식
- enforcement 설정의 evidence ref
- reviewer/evaluator/human approver가 발행한 attestation의 검증 policy
- 보호된 control plane에서 가져온 detailed review, final evaluation 및 approval
  record의 외부 digest pin

Repository의 `review-proposals/`는 author가 작성 가능한 초안일 뿐 Gate evidence가
아니다. Gate에는 보호된 control plane이 발행한 attestation ID, issuer, 대상
revision/digest 및 검증 결과가 필요하다. `review.actor_binding_id`와
`task.author_binding_id`가 같거나 enforcement evidence를 확인할 수 없으면
`BLOCKED_REVIEW_INDEPENDENCE`로 중단한다.

Project Profile, Project Agent, portable contract, 정본, Method/Compliance Profile
및 Skill의 상대 경로와 digest는 `aieng-text-v1`로 실제 파일에 대조한다. 선언만 있고
실체 digest를 확인할 수 없으면 승인 chain을 통과할 수 없다.
Profile-relative artifact 경로의 어느 segment에도 symbolic link, junction 또는
그 밖의 reparse point를 허용하지 않는다. 경계 밖 실체를 경계 안 경로로 우회
참조하면 `BLOCKED_PROJECT_CONTEXT`로 중단한다.

## 10. 어댑터 완료 조건

- 프로젝트 고유 값이 공통 코어에 유입되지 않았다.
- 모든 정본은 하나의 canonical path와 승인 리비전을 갖는다.
- project agent와 skill reference가 profile에 명시되어 있다.
- 가정 또는 미확인 값이 baseline으로 등록되지 않았다.
- protected operation과 rollback 경계가 정의되어 있다.
- review와 approval control plane이 AUTHOR write로부터 기계적으로 보호된다.
- 요구부터 증적과 승인까지 양방향 추적이 가능하다.
- schema 검증, 독립 리뷰, 최종 평가 및 사용자 승인이 같은 digest를 대상으로 한다.
