---
title: Project Overview
chapter: 07_PROJECTS
order: 01
version: 1.0.0
edition: First Edition
status: Public
---

# Project Overview

## プロジェクトフェーズ

```mermaid
graph LR
    A[開始] --> B[計画]
    B --> C[実行]
    C --> D[監視]
    D --> E[終了]
    E --> F[運用移行]
```

## AI Harness連携

| フェーズ | Design | Review | Test | Ops | Knowledge |
|----------|--------|--------|------|-----|-----------|
| 開始 | 憲章作成 | リスク評価 | - | - | テンプレート |
| 計画 | WBS生成 | 見積もりレビュー | テスト計画 | - | 過去実績 |
| 実行 | 設計支援 | コードレビュー | テスト生成 | 監視 | 文書整理 |
| 監視 | 変更設計 | 品質レビュー | 回帰テスト | 異常検知 | レポート |
| 終了 | - | 最終レビュー | 受入テスト | - | Lessons Learned |

## 成功基準

| 基準 | 目標 |
|------|------|
| 品質 | リリース後30日以内重大欠陥0 |
| 納期 | 計画±10% |
| コスト | 予算±10% |
| 知識 | Lessons Learned 10件以上登録 |

Previous
← README.md

Next
→ 02_PROJECT_INITIATION.md

AI Engineering OS First Edition
Part VII — Projects
Chapter 01 — Project Overview

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
