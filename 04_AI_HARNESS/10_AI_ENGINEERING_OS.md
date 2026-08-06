---
title: AI Engineering OS (Draft)
chapter: 04_AI_HARNESS
order: 10
version: 0.2.0
edition: First Edition
status: Draft
---

# AI Engineering OS（Draft）

## 目的

AI Engineering OSは、特定の製品、半導体、開発ツール、AIプロバイダー、
モデルversionに依存しない開発統制layerです。共通Engineering規則はCoreに置き、
製品仕様と個別開発知識はProject Agentと承認済みSkillへ分離します。

このOSが保証するのは、確率的modelの文章や実装が常に同一になるという絶対的な
決定性ではありません。次の条件を機械的に検証できる**統制された確定性
（controlled determinism）**です。

- どの承認済み入力とrevisionを使用したか
- 何が検証済み事実で、何が仮定または未確認か
- どの要求、設計、実装、試験、evidenceが相互に接続されるか
- どのAI能力bindingが作成、独立review、最終評価を担当したか
- ユーザーがどのrevisionを承認したか
- 必須情報がない場合、成功に見える状態へfallbackせず停止するか

## 非依存Architecture

```mermaid
flowchart TD
    U[Human Approver] --> C[AI Engineering Core Contract]
    C --> T[Task Contract]
    C --> R[Review and Approval Gate]
    C --> E[Evidence Graph / Quality Digital Twin]
    C --> B[Capability Binding Registry]
    C --> P[Project Adapter]
    P --> PA[Project Agent]
    P --> S[Approved Skill References]
    P --> K[Canonical Project Sources]
    B --> A1[Author Capability]
    B --> A2[Independent Reviewer Capability]
    B --> A3[Read-only Final Evaluator Capability]
    A1 --> R
    A2 --> R
    A3 --> R
    R --> U
```

| Layer | 含む内容 | 含まない内容 |
| --- | --- | --- |
| Core | 事実分類、権限境界、traceability、evidence、承認Gate | 製品名、board名、framework version |
| Capability Binding | 承認済みmodel・deployment・toolとRoleの接続 | 特定providerへの永続固定 |
| Project Adapter | 正本path、制約、要求ID、Project Agent | Global規則の再定義 |
| Skill Reference | 特定domainの分析手法と専門知識 | 暗黙的な自動継承 |
| Task Contract | scope、完了条件、試験、許可操作 | 会話記憶だけに存在する決定 |
| Evidence Graph | 要求から承認までをIDとhashで接続した状態 | 単純なlog保管 |

## Core原則

1. **Model非依存**: Coreは`AUTHOR`、`INDEPENDENT_REVIEWER`、
   `FINAL_EVALUATOR`という能力だけを定義し、実modelは承認済みregistryでbindingします。
2. **Project隔離**: 顧客、製品、board、cloud、framework固有情報をCoreへ置きません。
3. **明示的合成**: Agent継承を仮定しません。OrchestratorがProject Profile、
   Project Agent、Skillを明示的に検出し、runtime対応を確認して呼び出します。
4. **正本単一化**: 同一成果物には一つの承認済み正本だけを置きます。
5. **事実の状態化**: 事実、導出、仮定、未確認、要決定、承認済み決定を分離します。
6. **Fail closed**: 正本、承認、能力binding、試験、evidenceがなければGateを通しません。
7. **Revision固定**: review、評価、承認を正確なcommitとSHA-256へbindingします。
8. **人間による最終承認**: AI scoreは承認推奨であり、実行権限ではありません。

## 独立Review方式から一般化したQuality Gate

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> ReviewReady: author evidence complete
    ReviewReady --> Draft: score < 95 or category < 18 or blocking > 0
    ReviewReady --> ReviewPassed: score >= 95 and all categories >= 18 and blocking = 0
    ReviewPassed --> Draft: target revision changed
    ReviewPassed --> EvaluationPassed: final evaluation >= 95
    ReviewPassed --> Draft: final evaluation < 95
    EvaluationPassed --> Draft: target revision changed
    EvaluationPassed --> HumanApproved: explicit revision-bound approval
    EvaluationPassed --> Draft: human rejection
    HumanApproved --> Executable: approved operation and validity confirmed
    HumanApproved --> Draft: revision/scope/risk/expiry invalidation
    Executable --> Draft: revision/scope/risk/expiry invalidation
```

詳細reviewは次の5項目を各20点で評価します。

1. 要求・USDM・traceability
2. Architecture・責務・拡張性
3. 実装可能性・例外・運用
4. Verification・evidence・Quality Digital Twin
5. Security・risk・schedule

通過条件は、詳細review 95点以上、各項目18点以上、未解決blocking 0件、
必須試験・evidence・schema・双方向traceabilityの完了、読取専用最終評価95点以上、
対象revisionに対するユーザーの明示承認です。

## Project適用境界

現在のPhaseではOSの作成とreviewだけを行います。ユーザーhome、組織設定、
開発Repositoryにはinstallしません。配布可能なsourceとtemplateは
[`ai-engineering-os/`](ai-engineering-os/README.md)に保管し、実適用は別途承認された
導入taskで実施します。導入日程は未設定であり、本Draftの承認後に計画します。

Previous
← 09_AI_HARNESS_SUMMARY.md

Next
→ Part V — Quality

AI Engineering OS Draft
Part IV — AI Harness
Chapter 10 — AI Engineering OS
