---
title: Decision Support Agent
chapter: 04_AI_HARNESS
order: 07
version: 1.0.0
edition: First Edition
status: Public
---

# Decision Support Agent

## 意思決定支援機能

| 機能 | 説明 |
|------|------|
| リスク分析 | 変更・設計のリスク評価 |
| 代替案評価 | 複数案の比較・スコアリング |
| 影響予測 | 変更がシステム全体に与える影響 |
| データに基づく提言 | 過去データに基づく推奨 |

## 意思決定プロセス

```mermaid
graph LR
    A[課題] --> B[情報収集]
    B --> C[Decision Support Agent]
    C --> D[リスク分析]
    C --> E[代替案評価]
    D --> F[提言レポート]
    E --> F
    F --> G[人間の判断]
    G --> H[決定]
```

## 代替案評価マトリクス

| 観点 | 重み | 案A | 案B | 案C |
|------|------|-----|-----|-----|
| コスト | 20% | 8 | 6 | 9 |
| 工期 | 20% | 7 | 8 | 6 |
| リスク | 30% | 9 | 7 | 8 |
| 保守性 | 30% | 8 | 9 | 7 |

Previous
← 06_KNOWLEDGE_AGENT.md

Next
→ 08_PROMPT_ENGINEERING.md

AI Engineering OS First Edition
Part IV — AI Harness
Chapter 07 — Decision Support Agent

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
