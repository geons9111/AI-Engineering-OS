---
title: Review Agent
chapter: 04_AI_HARNESS
order: 03
version: 1.0.0
edition: First Edition
status: Public
---

# Review Agent

## レビュー機能

| 機能 | 説明 |
|------|------|
| コードレビュー | 規約準拠、論理エラー、セキュリティ |
| 設計レビュー | 完全性、一貫性、トレーサビリティ |
| ADRレビュー | 判断根拠、影響分析、代替案 |
| 品質チェック | 複雑度、重複、テスト網羅性 |

## レビュープロセス

```mermaid
graph LR
    A[コード提出] --> B[Review Agent自動レビュー]
    B --> C{重大問題?}
    C -->|Yes| D[自動拒否]
    C -->|No| E[ピアレビュー]
    E --> F[承認]
```

## レビュー基準

| 観点 | チェック内容 |
|------|-------------|
| 可読性 | 命名、コメント、構造 |
| 信頼性 | エラーハンドリング、リソース管理 |
| 保守性 | モジュール性、重複排除 |
| 安全性 | 境界チェック、初期化 |
| セキュリティ | バッファオーバーフロー、注入 |

## 品質向上

- レビュー結果の統計分析
- よくある欠陥パターンの学習
- チーム別品質傾向の可視化

Previous
← 02_DESIGN_AGENT.md

Next
→ 04_TEST_AGENT.md

AI Engineering OS First Edition
Part IV — AI Harness
Chapter 03 — Review Agent

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
