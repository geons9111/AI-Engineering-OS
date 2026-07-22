---
title: Design Process
chapter: 03_PROCESS
order: 03
version: 1.0.0
edition: First Edition
status: Public
---

# Design Process

## 概念設計 → 基本設計 → 詳細設計

```mermaid
graph LR
    A[概念設計] --> B[基本設計]
    B --> C[詳細設計]
    C --> D[実装]
```

### 概念設計

- システム全体像の定義
- 主要コンポーネントの選定
- 技術的制約の確認

### 基本設計

- インターフェース定義
- データフロー設計
- 状態遷移設計

### 詳細設計

- アルゴリズム詳細
- エラーハンドリング
- リソース使用計画

## 設計レビュー

| レビュー | 目的 | 参加者 |
|----------|------|--------|
| 概念設計レビュー | 方向性確認 | アーキテクト、PM |
| 基本設計レビュー | 構造検証 | リードエンジニア |
| 詳細設計レビュー | 実装可否 | 実装担当者 |

## AI支援設計

- Design Agent: アーキテクチャ案生成、ADRドラフト作成
- Review Agent: 設計書レビュー、チェックリスト照合
- Knowledge Agent: 過去設計パターンの提案

Previous
← 02_REQUIREMENTS_ENGINEERING.md

Next
→ 04_IMPLEMENTATION_PROCESS.md

AI Engineering OS First Edition
Part III — Process
Chapter 03 — Design Process

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
