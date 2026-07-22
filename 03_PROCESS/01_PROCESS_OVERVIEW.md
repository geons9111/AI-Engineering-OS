---
title: Process Overview
chapter: 03_PROCESS
order: 01
version: 1.0.0
edition: First Edition
status: Public
---

# Process Overview

## Vモデル + Agile + AIハイブリッド

```mermaid
graph TD
    A[要求分析] --> B[システム設計]
    B --> C[基本設計]
    C --> D[詳細設計]
    D --> E[実装]
    E --> F[単体テスト]
    F --> G[結合テスト]
    G --> H[システムテスト]
    H --> I[受入テスト]

    J[スプリント] --> K[デイリースクラム]
    K --> L[レビュー]
    L --> M[レトロスペクティブ]

    N[AI Harness] --> A
    N --> B
    N --> C
    N --> D
    N --> E
    N --> F
    N --> G
    N --> H
```

## プロセスフェーズ

| フェーズ | 期間 | AI Harness役割 |
|----------|------|----------------|
| 要求 | 1-2週 | 要求整理、類似プロジェクト検索 |
| 設計 | 2-4週 | アーキテクチャ提案、ADR生成 |
| 実装 | 4-8週 | コード生成、静的解析 |
| テスト | 2-4週 | テスト生成、カバレッジ分析 |
| リリース | 1週 | 品質ゲート評価、リリースノート生成 |

## メトリクス

| メトリクス | 目標 |
|-----------|------|
| 要求追跡率 | 100% |
| コードレビュー率 | 100% |
| 単体テストカバレッジ | > 80% |
| 欠陥発生密度 | < 0.5/KLOC |

Previous
← README.md

Next
→ 02_REQUIREMENTS_ENGINEERING.md

AI Engineering OS First Edition
Part III — Process
Chapter 01 — Process Overview

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
