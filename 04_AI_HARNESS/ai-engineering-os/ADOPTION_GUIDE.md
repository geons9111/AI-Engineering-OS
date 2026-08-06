# Adoption Guide

## 1. 현재 경계

이 package는 `draft-not-deployed` 상태다. 이 문서는 향후 도입 절차를 정의하지만
현재 사용자 home, 조직 설정 또는 개발 repository에 어떤 파일도 설치하지 않는다.
도입 일정은 package 승인 후 별도 task에서 정한다.

Package의 PowerShell reference tool은 **PowerShell 7.5 이상**을 요구한다.
`#Requires -Version 7.5`가 실행 전에 이전 host를 fail-closed로 거부한다. 이 요구는
portable Core 계약의 AI 제품·OS 독립성과 별개인 reference implementation 전제다.

## 2. Trust Root

`manifest.json`은 package payload의 path와 canonical SHA-256을 열거한다.
`manifest.sha256`은 manifest의 detached digest다. 신뢰의 시작점은 sidecar 파일
자체가 아니라 release attestation 또는 승인된 project profile에 외부 고정된
`core.manifest_sha256`이다.

Manifest와 project profile의 `approval_ref`는 보호된 control plane에 미리 예약된
외부 approval record ID다. 승인 대상 안에 자기 자신의 digest를 넣는
self-reference를 사용하지 않는다. Reviewer는 `approval_ref`가 포함된 candidate를
동결하고, 사람은 그 변경되지 않은 digest를 승인한다.

검증자는 다음을 모두 확인해야 한다.

1. 외부 pin과 canonical `manifest.json` SHA-256 일치
2. `manifest.sha256`과 manifest SHA-256 일치
3. manifest 목록과 package directory의 payload 파일 집합이 정확히 일치
4. 각 payload의 canonical SHA-256 일치
5. ordinal path 순서의 artifact-set digest 일치
6. status, activation, distribution active 상태의 일관성

`tools/verify-package.ps1`이 이 절차의 reference implementation이다.
`tools/update-draft-manifest.ps1`은 비활성 draft에서만 payload 목록과 digest를
재생성하며 reviewed/approved/deployed manifest는 수정하지 않는다.

Draft freeze 범위는 manifest에 열거된 package payload뿐이다. 배포 전에는
repository root의 `AGENTS.md`나 상위 harness 문서를 integration surface로 pin하지
않는다. 해당 파일은 별도 도입 task에서 생성하고 그 project revision으로 검증한다.

## 3. Canonicalization `aieng-text-v1`

- path는 package root 기준 `/` separator를 사용한다.
- path 정렬은 Unicode code unit 기준 `StringComparer.Ordinal`이다.
- `.md`, `.json`, `.csv`, `.ps1`, `.gitattributes`는 UTF-8 text로 해석한다.
- UTF-8 BOM을 제거하고 CRLF와 CR을 LF로 정규화한 byte를 hash한다.
- 그 밖의 파일은 raw byte를 hash한다.
- artifact-set 입력은 각 payload마다
  `<lowercase hex><two spaces><path><LF>` 형식이다.
- `manifest.json`과 `manifest.sha256`은 payload 집합에서 제외하며 별도로 검증한다.

Repository의 `.gitattributes`도 LF를 요구하지만 hash 결과는 checkout 설정에
의존하지 않는다.

## 4. Project 배포 Mapping

| Package source | Project target | 비고 |
| --- | --- | --- |
| `schemas/*.schema.json` | `.ai-engineering/schemas/` | local schema 정본 |
| `templates/project-profile.template.json` | `.ai-engineering/project-profile.json` | template 해제 후 승인 |
| `templates/capability-registry.template.csv` | `.ai-engineering/registries/capability-registry.csv` | profile 기준 상대 경로와 digest 고정 |
| `templates/task-contract.template.json` | `.ai-engineering/task-contracts/<task>.json` | task별 revision |
| `templates/review-record.template.json` | author가 쓸 수 없는 review control plane | repository copy는 proposal만 |
| `templates/approval-record.template.json` | author가 쓸 수 없는 approval control plane | protected attestation 필요 |
| `distributions/portable/AGENTS.template.md` | `AGENTS.md` | 모든 placeholder 치환 |
| `distributions/github-copilot/*.agent.md` | `.github/agents/` | 별도 도입 승인 필요 |

Skill은 Project Profile의 `skill_refs`에 직접 등록한다. Artifact/AC/validation/
execution/evidence의 task-level traceability는 Task Contract가 정본이며, 같은
정보의 별도 registry 또는 matrix를 복제하지 않는다.

JSON instance는 `$schema` URI에 의존하지 않는다. 다음처럼 schema path를 명시해
offline으로 검증한다.

```powershell
.\tools\verify-contract.ps1 -Kind project-profile `
  -Path .\templates\project-profile.template.json
```

Draft 2020-12 cross-validator 확인은 strict Ajv와 `ajv-formats`를 사용한다.
Full approval 전에는 project profile, completed task, detailed review, final evaluation,
human approval의 exact binding을 함께 확인한다.

```powershell
.\tools\verify-approval-chain.ps1 `
  -ProjectProfile <profile.json> -TaskContract <task.json> `
  -DetailedReview <review.json> -FinalEvaluation <evaluation.json> `
  -ApprovalRecord <approval.json> `
  -ExpectedManifestSha256 <externally-pinned-sha256> `
  -ExpectedProjectProfileSha256 <frozen-profile-sha256> `
  -ExpectedTaskContractSha256 <frozen-task-sha256> `
  -ExpectedDetailedReviewSha256 <control-plane-review-sha256> `
  -ExpectedFinalEvaluationSha256 <control-plane-evaluation-sha256> `
  -ExpectedApprovalRecordSha256 <control-plane-approval-sha256> `
  -ExpectedHumanAuthoritySourceSha256 <governance-policy-sha256> `
  -ExpectedAttestationPolicySourceSha256 <attestation-policy-sha256> `
  -AttestationVerificationRef <approved-policy-source-id> `
  -EvaluationTime <approved-evaluation-time>
```

Task의 `project.profile_sha256`은 `aieng-text-v1`의 UTF-8 BOM 제거와 LF 정규화를
project profile text에 적용한 digest다.

Package contract regression은 workspace를 수정하지 않는 isolated temporary fixture로
실행한다.

```powershell
.\tools\test-contracts.ps1
```

`EvaluationTime`은 현재 시각의 암묵적 사용을 금지하기 위해 필수다. Verifier는
capability registry에서 AUTHOR, INDEPENDENT_REVIEWER, FINAL_EVALUATOR,
HUMAN_APPROVER row를 ordinal ID로 찾아 status, 승인일, 만료일, policy와 독립성
선언을 확인한다.

모든 registry와 contract timestamp는 `YYYY-MM-DDTHH:mm:ss[.fffffff]Z` 또는
명시적 `+/-HH:mm` offset을 가진 RFC 3339 형식이어야 한다. Locale 형식, 날짜 없는
시간, offset 없는 날짜/시간 및 실행 시각에 의존하는 축약값은 거부한다.

Capability registry의 AI row는 `approval_authority_ref`로 human approver binding을
가리킨다. HUMAN_APPROVER row는 자기 binding이 아니라
`capability_registry.human_approver_authority_source_id`와 같은 governance policy
source ID를 가리킨다. 해당 policy source의 file digest와
`ExpectedHumanAuthoritySourceSha256` 외부 pin이 모두 일치해야 한다.
모든 authority source ID는 capability registry의 모든 binding ID와 ordinal 기준으로
달라야 하며, registry의 bound/unbound 모든 row에 있는 `policy_ref`가
`authority.policy_sources`에서 해석되어야 한다.

Project Profile과 Task Contract의 frozen digest, detailed review, final evaluation
및 approval record의 expected digest, attestation policy source digest와
`AttestationVerificationRef`는 검증 대상 repository 사본에서 계산하지 않고,
승인된 freeze record 또는 AUTHOR가 쓸 수 없는 control plane에서 별도로 가져온다.
이 입력이 없으면
`verify-approval-chain.ps1`은 full-chain 성공을 반환하지 않는다.

Approved Project Profile의 portable contract, project agent, authority source,
Method/Compliance Profile 및 Skill 상대 경로는 profile directory 안에 있어야 하며
각 선언 digest를 실제 `aieng-text-v1` digest에 대조한다.

## 5. Runtime Composition

Agent profile 상속은 portable contract가 아니다. Project Profile은 runtime별로
다음 중 하나를 승인한다.

| Mode | 의미 | 조건 |
| --- | --- | --- |
| `inline-profile` | orchestrator가 project agent profile을 읽어 bounded context로 사용 | profile hash 검증 |
| `manual-selection` | 사용자가 project agent를 명시 선택 | 선택 절차 evidence |
| `verified-subagent` | runtime의 agent-to-agent 호출을 사용 | 실제 호출 시험 evidence |

GitHub Copilot source distribution의 기본 방식은 `inline-profile`이다.
`disable-model-invocation: true`인 Project Agent를 자동 subagent로 호출한다고
가정하지 않는다. 검증된 runtime binding이 없으면 수동 선택을 요청하고
`BLOCKED_AGENT_INVOCATION`으로 중단한다.

## 6. CSV Encoding

`*_json` column은 JSON text를 CSV field로 저장한다. 예:

```csv
independent_from_json
"[""BINDING-AUTHOR-0001"",""BINDING-REVIEWER-0001""]"
```

Parser는 먼저 CSV를 해석한 후 해당 cell을 JSON array로 해석해야 한다. 임의의
쉼표 delimiter를 추가로 정의하지 않는다.

## 7. 도입 Gate

1. package detailed review 95점 이상, 각 영역 18점 이상, blocking 0
2. read-only final evaluation 95점 이상
3. package manifest SHA-256에 대한 사용자 승인
4. project profile과 control plane 설계
5. read-only dry run
6. protected operation별 사용자 승인

어느 단계에서도 model 또는 tool이 이용 불가하면 자동 대체하지 않는다.
