---
title: Knowledge Agent
chapter: 04_AI_HARNESS
order: 06
version: 1.0.0
edition: First Edition
status: Public
---

# Knowledge Agent

## 知識管理機能

| 機能 | 説明 |
|------|------|
| 文書整理 | 自動分類・タグ付け・要約 |
| 知見抽出 | レビュー・テストから知見を抽出 |
| 検索 | 意味ベース検索・類似文書検索 |
| 整合性管理 | 文書間の矛盾検出 |

## 知識サイクル

```mermaid
graph LR
    A[文書作成] --> B[Knowledge Agent]
    B --> C[自動分類]
    C --> D[Knowledge Base登録]
    D --> E[検索・活用]
    E --> F[フィードバック]
    F --> B
```

## 文書整理

- ADRの自動リンク生成
- 設計書のセマンティック検索
- Lessons Learnedのパターン抽出
- 用語集の自動更新

## AI知識の品質基準

| 基準 | 説明 |
|------|------|
| 正確性 | 事実に基づく記述 |
| 完全性 | 必要な情報の網羅 |
| 一貫性 | 他文書との矛盾なし |
| 追跡可能性 | 出典・バージョン明記 |

Previous
← 05_OPS_AGENT.md

Next
→ 07_DECISION_SUPPORT_AGENT.md

AI Engineering OS First Edition
Part IV — AI Harness
Chapter 06 — Knowledge Agent

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
