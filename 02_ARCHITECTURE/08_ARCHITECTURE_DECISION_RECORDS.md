---
title: Architecture Decision Records
chapter: 02_ARCHITECTURE
order: 08
version: 1.0.0
edition: First Edition
status: Public
---

# Architecture Decision Records

## ADRの目的

アーキテクチャ上の重要な決定を文書化し、追跡可能性を確保します。

## ADRの構造

```markdown
# ADR-NNNN: タイトル

## ステータス
- 提案 / 承認 / 棄却 / 非推奨 / 置換

## コンテキスト
決定が必要となった背景

## 決定
採用した方針

## 影響
システム全体への影響分析

## 代替案
検討したが採用しなかった案

## 関連ADR
- ADR-NNNN: 関連する決定
```

## ADR例

### ADR-0001: AI推論エンジンの選択

| 項目 | 内容 |
|------|------|
| ステータス | 承認 |
| コンテキスト | リアルタイムAI推論が必要 |
| 決定 | ONNX Runtime + NPUドライバを採用 |
| 影響 | モデル変換フローが必要 |
| 代替案 | TensorRT Lite（NXPサポート未整備） |

## ADRライフサイクル

```mermaid
graph LR
    A[提案] --> B[レビュー]
    B --> C[承認]
    C --> D[実装]
    D --> E[評価]
    E --> F[維持]
    E --> G[非推奨]
    G --> H[置換]
```

## AI Harness連携

Design AgentがADRドラフトを生成し、Review Agentがレビューします。

Previous
← 07_SECURITY_ARCHITECTURE.md

Next
→ 09_ARCHITECTURE_SUMMARY.md

AI Engineering OS First Edition
Part II — Architecture
Chapter 08 — Architecture Decision Records

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
