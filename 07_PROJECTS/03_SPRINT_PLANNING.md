---
title: Sprint Planning
chapter: 07_PROJECTS
order: 03
version: 1.0.0
edition: First Edition
status: Public
---

# Sprint Planning

## 計画プロセス

```mermaid
graph LR
    A[バックログ] --> B[見積もり]
    B --> C[スプリント目標設定]
    C --> D[タスク割当]
    D --> E[AI Harness確認]
    E --> F[コミットメント]
```

## AI支援見積もり

- 過去類似タスクの実績検索
- 複雑度の自動評価
- リスク調整付き見積もり
- 不確実性の可視化

## テンプレート

| 項目 | 内容 |
|------|------|
| スプリント目標 | 1文で表現 |
| スコープ | 含むストーリー |
| 予定ベロシティ | 過去3スプリント平均 |
| リスク | スプリント内リスク |
| AI支援項目 | どのAgentを活用 |

Previous
← 02_PROJECT_INITIATION.md

Next
→ 04_DAILY_EXECUTION.md

AI Engineering OS First Edition
Part VII — Projects
Chapter 03 — Sprint Planning

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
