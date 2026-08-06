# AI Engineering OS Package

## 현재 상태

| 항목 | 값 |
| --- | --- |
| Package | `ai-engineering-os` |
| Version | `0.2.0-draft` |
| 상태 | 작성 및 리뷰 대상 |
| 사용자 전역 설치 | 하지 않음 |
| 개발 리포지토리 적용 | 하지 않음 |
| 제품·AI 공급자 종속 | 없음 |

이 디렉터리는 플랫폼 중립 코어와 배포용 템플릿의 정본이다. 표준 위치인
`.github/agents/`, 사용자 홈 또는 다른 개발 리포지토리에는 아직 복사하지 않는다.
`tools/*.ps1` reference implementation은 PowerShell 7.5 이상에서 fail-closed로
실행한다. Core 계약 자체는 특정 운영체제, AI 공급자 또는 model에 종속되지 않는다.

## 패키지 구성

| 경로 | 역할 |
| --- | --- |
| `manifest.json` | 패키지 버전, 상태, 규범 문서 및 리뷰 정책 |
| `manifest.sha256` | 외부 pin과 대조하는 detached manifest digest |
| `core/ENGINEERING_PRINCIPLES.md` | Engineering/Repository/Knowledge/Operations First 원칙 |
| `core/CORE_CONTRACT.md` | 변경 불가 안전 커널과 정보 처리 계약 |
| `core/PROJECT_ADAPTER_CONTRACT.md` | 프로젝트별 정보와 에이전트의 분리 계약 |
| `core/REVIEW_AND_APPROVAL.md` | 95점 독립 리뷰, 최종 평가, 사용자 승인 Gate |
| `core/METHOD_PROFILE_CONTRACT.md` | MECE, CPS, USDM 및 compliance의 선택형 적용 계약 |
| `schemas/` | 프로젝트, 작업, 리뷰 기록의 기계 검증 스키마 |
| `templates/` | 프로젝트 프로필, 작업 계약, 리뷰·승인 및 capability registry 원본 |
| `tools/` | package 무결성과 contract 의미 검증 reference tool |
| `ADOPTION_GUIDE.md` | 비활성 source를 승인된 project 구성으로 전환하는 절차 |
| `distributions/portable/` | AI 제품과 무관한 `AGENTS.md` 배포 템플릿 |
| `distributions/github-copilot/` | Copilot용 오케스트레이터와 리뷰 에이전트 원본 |

## 설계 원칙

### 1. 코어와 프로젝트 지식 분리

코어에는 사실 분류, 승인, 증적, 추적성 및 실패 정책만 둔다. 제품 요구, 기술
스택, 하드웨어, 고객 규칙 및 일정은 프로젝트 프로필과 개별 프로젝트 에이전트에
둔다. 한 프로젝트의 지식이 다른 프로젝트로 암묵적으로 전파되어서는 안 된다.

### 2. 모델 대신 역량을 참조

규범 문서는 특정 공급자 또는 모델명을 실행 조건으로 사용하지 않는다.
`capability-registry.template.csv`의 승인된 바인딩이 다음 역량을 충족해야 한다.

- `AUTHOR`: 계획, 요구, 설계, 구현, 시험 및 보고서 작성
- `INDEPENDENT_REVIEWER`: 작성 세션과 분리된 읽기 전용 상세 리뷰
- `FINAL_EVALUATOR`: 파일을 변경하지 않는 종합 평가
- `HUMAN_APPROVER`: 주요 변경과 실행의 최종 승인

모델이 교체되어도 계약과 Gate는 유지된다. 바인딩이 없거나 만료되면 자동
대체하지 않고 `BLOCKED_CAPABILITY_BINDING`으로 중단한다.

Project Profile은 capability registry의 canonical path와 SHA-256을 고정한다.
Full approval-chain 검증은 네 역할의 row, 승인 상태, 평가 시각 기준 유효기간,
reviewer/evaluator 독립성 선언을 실제 CSV에서 확인한다. AI 역할은 human approver
binding의 승인을 받고, human approver binding은 자기 자신이 아니라 Project
Profile에 고정된 외부 governance policy source와 그 digest에서 권한을 얻는다.

### 3. 라이브 원격 참조 금지

개발 프로젝트가 이 리포지토리의 변경 가능한 브랜치를 실시간으로 참조하면
재현성이 깨진다. 적용 시에는 승인된 OS 릴리스를 스냅샷으로 배포하고
`core.version`과 externally attested `core.manifest_sha256`을 프로젝트 프로필에
고정한다. sidecar만 신뢰하지 않고 release attestation 또는 승인 기록의 외부 pin과
대조한다. 업그레이드는
프로필 변경, 독립 리뷰 및 사용자 승인으로 수행한다.

### 4. 암묵적 기억 금지

대화 이력과 개인 메모는 설계 입력으로 분석할 수 있지만, 런타임 정본이 아니다.
반복 사용해야 하는 결정은 승인된 프로젝트 프로필, ADR, 요구 또는 스킬
reference로 승격하고 리비전과 해시를 기록한다.

Project Profile의 `skill_refs`가 승인된 개별 Skill의 registry 역할을 하며 별도의
중복 CSV를 두지 않는다. Task Contract의 artifact, acceptance criterion, validation,
execution 및 evidence 역참조가 task 범위의 canonical traceability graph다.

## 향후 적용 순서

1. 이 패키지를 95점 Gate로 리뷰하고 승인 가능한 릴리스로 고정한다.
2. 사용자 또는 조직 범위에 `ai-engineering` 오케스트레이터를 설치한다.
3. 개발 리포지토리에 프로젝트 프로필과 개별 프로젝트 에이전트를 작성한다.
4. 프로젝트 정본, 스킬, capability 바인딩 및 필수 증적을 등록한다.
5. 드라이런에서 읽기 전용 분석과 리뷰만 수행한다.
6. 사용자 승인 후에만 편집, 외부 시스템 변경, merge, 실기 또는 release 권한을 연다.

## 변경 규칙

- 규범 변경은 package version을 올린다.
- 안전 커널 완화는 호환 변경으로 취급하지 않는다.
- 배포 산출물은 같은 릴리스의 코어 계약과 의미가 일치해야 한다.
- 내용 변경 후 이전 리뷰, 평가 및 digest는 무효다.
- `manifest.json`의 상태가 `approved-not-deployed` 또는 `deployed`가 아니면 운영
  적용하지 않는다.
- manifest 목록과 실제 package payload 집합이 다르면 무결성 실패다.
- draft package freeze에는 `manifest.json`이 열거한 package payload만 포함한다.
  아직 배포하지 않은 repository `AGENTS.md` 또는 상위 harness 문서는 freeze
  대상이나 integration pin으로 선언하지 않는다.

## Registry 표현

CSV의 `*_json` column은 JSON text를 RFC 4180 CSV field로 저장한다. 먼저 CSV를
해석한 뒤 cell을 JSON으로 해석하며, 쉼표 기반의 별도 delimiter를 추정하지 않는다.

`tools/test-contracts.ps1`은 draft template, 승인 가능한 full chain, placeholder,
blocking waiver, protected-operation floor, invalidation, binding expiry, 외부 trust
pin, RFC 3339 time, ordinal traceability 및 target mismatch의 정·반례를 임시
directory에서 검증하고 흔적을 제거한다.
