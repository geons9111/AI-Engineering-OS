# Review and Approval Contract

## 1. 역할

| 역할 | 책임 | 변경 권한 |
| --- | --- | --- |
| `AUTHOR` | 계획, 요구, 설계, 구현, 시험, 보고서와 판정안 작성 | 승인 범위 내 |
| `INDEPENDENT_REVIEWER` | 고정된 대상 리비전을 100점 기준으로 상세 리뷰 | 없음 |
| `FINAL_EVALUATOR` | 리뷰와 증적을 종합해 점수와 권고만 제시 | 없음 |
| `HUMAN_APPROVER` | 주요 변경과 실행을 최종 승인 또는 반려 | 보호된 control plane만 |

역할은 모델명이 아니다. 실행 시 승인된 capability registry 항목으로 해석한다.
`INDEPENDENT_REVIEWER`와 `FINAL_EVALUATOR`는 author와 분리된 세션에서 수행해야 하며
파일을 변경해서는 안 된다.

## 2. 리비전 불변 규칙

리뷰 대상은 commit, artifact 목록 및 SHA-256 집합으로 동결한다. 리뷰 시작 후
공백, 문서, 코드, 스키마 또는 manifest를 포함해 대상 파일이 하나라도 바뀌면
기존 상세 리뷰, 최종 평가 및 사용자 승인은 무효다. 수정된 리비전으로 전체
Gate를 다시 실행한다.

## 3. 상세 리뷰 100점 Rubric

### 3.1 요구·USDM·추적성 — 20점

- 목적, 요구, 사양 및 수용 조건이 구분되어 있다.
- 수용 조건이 측정 가능하고 한 조건씩 기술되어 있다.
- 안정 ID와 양방향 traceability가 있다.
- 정본, 우선순위, 리비전 및 변경 절차가 단일하고 명확하다.
- 가정, 미확인 및 충돌이 baseline과 분리되어 있다.

### 3.2 아키텍처·책임·확장성 — 20점

- 코어, 바인딩, 프로젝트 어댑터 및 스킬 책임이 분리되어 있다.
- AI 제품의 암묵적 상속이나 기억에 의존하지 않는다.
- 인터페이스, 실패 경계, 데이터 흐름 및 소유권이 명확하다.
- 다른 도메인과 프로젝트로 확장해도 제품 고유 값이 누출되지 않는다.
- 변경 영향과 호환성 정책이 정의되어 있다.

### 3.3 구현 가능성·예외·운영 — 20점

- 입력, 출력, 상태 전이 및 완료 조건이 실행 가능하게 정의되어 있다.
- 누락, 충돌, 도구 실패, 모델 부재 및 rollback을 처리한다.
- 승인 전 protected operation이 제안으로 제한된다.
- 운영 책임, 에스컬레이션 및 반복 한계가 있다.
- 문서와 템플릿이 실제 배포 경로로 변환 가능하다.

### 3.4 검증·증적·Quality Digital Twin — 20점

- 요구별 필수 시험과 판정 기준이 정의되어 있다.
- 실제 실행과 미실행을 구분한다.
- artifact, test, execution, evidence, review 및 approval이 ID와 hash로 연결된다.
- 증적 무결성, 보존, 접근 경계 및 재현 조건이 있다.
- 변경 시 오래된 review, approval 및 evidence 상태가 무효화된다.

### 3.5 보안·리스크·일정 — 20점

- 자격 증명, 개인정보, 고객·계약 자료의 경계가 있다.
- 외부 AI·Issue·Cloud 서비스로 전송할 데이터의 승인 조건이 있다.
- 안전, 보안, 규정 및 일정 risk가 owner와 조건을 갖는다.
- 적합 근거가 없을 때 `미확인/미평가`로 처리한다.
- release, 배포, 실기 및 외부 쓰기가 명시 승인에 묶인다.

각 영역은 근거 path와 확인 결과로 점수를 설명해야 한다. 정보가 없는데 만점을
주거나 총점을 먼저 정한 뒤 역산하면 안 된다.

## 4. Finding Severity

| Severity | 기준 | Gate |
| --- | --- | --- |
| `blocking` | 법령·정책·보안·안전 위반, 정본 충돌, 요구/AC 불일치, 필수 승인·시험·증적 누락, 잘못된 성공 가능성 | 반드시 중단 |
| `major` | 구현, 검증, 운영, 유지보수 또는 확장성에 중대한 영향 | 수정 후 재리뷰 |
| `minor` | 적합성 또는 안전을 훼손하지 않는 제한적 개선 | 기록하고 정책에 따라 처리 |

리뷰어는 확인된 결함과 정보 부족을 구분한다. 모든 finding에는 ID, severity,
근거 path, 영향받는 requirement 또는 contract field, 영향, 수정 조건이 있어야 한다.
Finding status는 `open` 또는 `resolved`만 허용한다. Blocking finding은 human waiver
또는 risk acceptance로 통과시킬 수 없으며, 수정된 대상에 대한 새 review에서
blocking finding이 없어야 한다.

## 5. 통과 조건

다음을 모두 충족해야 `APPROVAL_RECOMMENDED`가 된다.

1. 상세 리뷰 총점 `>= 95`
2. 모든 영역이 `>= 18`
3. 미해결 `blocking = 0`
4. 필수 시험, 증적, schema 및 traceability 완료
5. final evaluator 총점 `>= 95`
6. reviewer와 evaluator의 바인딩·독립성·유효기간 확인
7. author가 쓸 수 없는 control plane의 review·approval attestation 검증
8. 승인된 freeze record의 Project Profile·Task Contract digest와 control plane에서
   별도로 가져온 detailed review·final evaluation·approval record digest가 검증
   대상 파일과 일치

이 상태도 승인이 아니다. 정확한 대상 리비전, 범위, 조건 및 유효기간을 명시한
사용자 승인 후에만 `HUMAN_APPROVED`가 된다.

## 6. Gate

| Gate | 필수 제시물 | 승인 전 금지 |
| --- | --- | --- |
| `G0_PLAN` | scope, 제외 범위, task contract, risk, 완료 조건 | baseline 변경과 구현 시작 |
| `G1_BASELINE` | 요구·설계·평가 계획, traceability, 독립 리뷰 | 승인 설계 밖 구현 |
| `G2_CHANGE` | diff, 시험 결과, 증적, review, evaluation | merge, force push, tag |
| `G3_EXTERNAL` | 대상 시스템·장비, 절차, 정지 조건, rollback | 외부 쓰기와 실기 조작 |
| `G4_RELEASE` | 불변 artifact, checksum, 잔여 risk, release 판정안 | 배포, 서명, release |

Jira, Issue, PLM 또는 QMS 변경은 각 Gate에서 별도 승인된 batch와 불변 대상 ID를
가져야 한다.

## 7. 리뷰 루프

```mermaid
flowchart LR
    A[Author freezes revision] --> R[Independent detailed review]
    R -->|score below 95 or category below 18 or blocking| F[Author remediation]
    F --> A
    R -->|pass| E[Read-only final evaluation]
    E -->|score below 95| F
    E -->|pass| H[Human approval]
    H -->|reject| F
    H -->|approve exact revision| X[Approved operation]
```

동일 blocking이 두 번의 재리뷰 후에도 남거나 milestone에 영향을 주면 자동 반복을
중단하고 선택지, 일정 영향 및 필요한 결정을 사용자에게 보고한다.

## 8. Final Evaluator 출력 제한

Final evaluator는 다음만 반환한다.

- 대상 revision과 digest 일치 여부
- 5개 rubric 영역 점수와 총점
- unresolved blocking 수
- 필수 시험·증적·독립성 충족 여부
- `APPROVAL_RECOMMENDED` 또는 `RETURN_RECOMMENDED`
- `RETURN_RECOMMENDED` 또는 `BLOCKED`일 때 하나 이상의 구조화된 finding
- 짧은 근거

파일 수정, 새 요구 생성, 결함 수정 또는 사용자 대신 승인을 수행하면 안 된다.
통과하는 Final Evaluation에는 finding이 없어야 한다. 실패하는 Final Evaluation의
finding은 ID, severity, evidence path, 영향 및 closure condition을 포함해야 한다.

## 9. 승인 기록

사용자 승인에는 approval ID, detailed review ID, final evaluation ID, approver binding,
대상 project/task/revision/digest,
scope, 조건, 승인 시각, 만료 또는 실효 조건을 기록한다. 대상 파일, 요구, 수용
조건, risk, 시험 범위 또는 core manifest SHA-256이 바뀌면 승인은 자동 실효된다.

Review와 approval의 권위 있는 기록은 AUTHOR가 쓸 수 없는 control plane에서
attestation으로 발행해야 한다. Repository에 보관하는 사본만으로 독립성과 사람
승인을 증명하면 안 된다.

Full-chain verifier의 profile/task freeze digest, control-plane record digest,
governance/attestation policy-source digest 및 `attestation_verification_ref`는
검증 대상 repository가 아니라 승인된 freeze record와 보호된 control plane에서
별도로 가져와야 한다. 동일 파일에서 계산한 값을 다시 입력하는 것은 local
consistency만 증명하며 Gate evidence가 아니다. 외부 pin이 없거나 하나라도 다르면
verifier는 성공을 반환하지 않는다.

승인 대상 manifest 또는 project profile 안에 그 대상 자체의 digest를 넣지 않는다.
대신 리뷰 전에 보호된 control plane의 approval ID를 예약해 `approval_ref`로 고정하고,
사람은 변경되지 않은 대상 digest에 대해 외부 approval record를 발행한다.
