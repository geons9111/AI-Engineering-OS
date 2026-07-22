---
title: Project Quality Gates
chapter: 07_PROJECTS
order: 06
version: 1.0.0
edition: First Edition
status: Public
---

# Project Quality Gates

## Gate 1〜4

```mermaid
graph LR
    A[Gate 1<br>要求承認] --> B[Gate 2<br>設計承認]
    B --> C[Gate 3<br>実装完了]
    C --> D[Gate 4<br>リリース承認]
```

| Gate | 名称 | 基準 |
|------|------|------|
| G1 | 要求承認 | 要求仕様書承認、トレーサビリティ100% |
| G2 | 設計承認 | 設計書承認、ADR完了、セキュリティレビュー |
| G3 | 実装完了 | 静的解析0警告、テストカバレッジ>80%、レビュー完了 |
| G4 | リリース承認 | 全テスト通過、SBoM完成、運用手順書完成 |

## AI自動評価

- Review Agent: コード品質自動評価
- Test Agent: カバレッジ自動測定
- Knowledge Agent: 文書整合性チェック
- Decision Support Agent: リスク評価

Previous
← 05_REVIEW_AND_RETROSPECTIVE.md

Next
→ 07_PROJECT_DOCUMENTATION.md

AI Engineering OS First Edition
Part VII — Projects
Chapter 06 — Project Quality Gates

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
