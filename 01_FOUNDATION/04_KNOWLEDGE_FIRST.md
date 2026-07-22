---
title: Knowledge First
chapter: 01_FOUNDATION
order: 04
version: 1.0.0
edition: First Edition
status: Public
---

# Knowledge First

## はじめに

企業の資産とは何でしょうか。設備？製品？ソースコード？AI Engineering OSは、これらすべてを超えて、Knowledge（知識）を企業の最大の資産と考えます。

## Knowledge First とは

知識を副産物として扱うのではなく、Engineering活動の中心に置き、継続的に蓄積・進化・共有する考え方です。

## Knowledge の 3つの層

### 1. Explicit Knowledge（形式知）

文書化され、共有可能な知識です。

- 要求仕様書、設計書、ADR、テスト計画、運用手順書

### 2. Tacit Knowledge（暗黙知）

個人の経験や勘に基づく知識です。AIを活用して形式知へ変換します。

### 3. AI Knowledge（AI知識）

AIが学習・生成する知識です。コードパターン分析、品質傾向予測など。

## Knowledge Cycle

```mermaid
graph LR
    A[Create] --> B[Store]
    B --> C[Share]
    C --> D[Apply]
    D --> E[Evolve]
    E --> A
```

## Knowledge Repository

```
Repository/
├── docs/
├── adr/
├── reviews/
├── lessons-learned/
├── operations/
├── quality/
└── ai-knowledge/
```

## Knowledge First の原則

| 原則 | 説明 |
|------|------|
| Write to Learn | 書くことで考えを整理する |
| Document by Design | 設計と同時に文書化する |
| Review to Refine | レビューで知識を磨く |
| Share to Multiply | 共有することで価値を倍増させる |
| Evolve Continuously | 知識は常に進化させる |

Previous
← 03_OPERATIONS_FIRST.md

Next
→ 05_AI_ORCHESTRATION_FIRST.md

AI Engineering OS First Edition
Part I — Foundation
Chapter 04 — Knowledge First

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
