---
title: Design Agent
chapter: 04_AI_HARNESS
order: 02
version: 1.0.0
edition: First Edition
status: Public
---

# Design Agent

## 設計支援機能

| 機能 | 説明 | 入出力 |
|------|------|--------|
| アーキテクチャ提案 | 要求からアーキテクチャ案を生成 | 要求 → 図・説明 |
| 設計書生成 | テンプレートに基づく設計書作成 | 要件 → Markdown |
| ADR支援 | 決定記録のドラフト生成 | コンテキスト → ADR |
| パターン提案 | 過去設計パターンの推奨 | 要件 → パターン |

## 協調プロセス

```mermaid
graph LR
    A[エンジニア] -->|要求| B[Design Agent]
    B -->|案| A
    A -->|フィードバック| B
    B -->|最終案| C[Review Agent]
    C --> D[承認]
```

## プロンプトテンプレート

### アーキテクチャ提案

```
あなたは組込みシステムのアーキテクトです。
以下の要求に基づき、アーキテクチャ案を提案してください。

[要求]
{requirements}

[制約]
- ハードウェア: NXP i.MX95
- レイテンシ: < 10ms
- 安全レベル: ASIL-B

[出力形式]
1. 構成図（Mermaid）
2. 各コンポーネントの説明
3. インターフェース定義
4. リスクと対策
```

Previous
← 01_AI_HARNESS_OVERVIEW.md

Next
→ 03_REVIEW_AGENT.md

AI Engineering OS First Edition
Part IV — AI Harness
Chapter 02 — Design Agent

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
