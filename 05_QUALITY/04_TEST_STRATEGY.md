---
title: Test Strategy
chapter: 05_QUALITY
order: 04
version: 1.0.0
edition: First Edition
status: Public
---

# Test Strategy

## テストピラミッド

```mermaid
graph TD
    A[受入テスト] --> B[システムテスト]
    B --> C[結合テスト]
    C --> D[単体テスト]
```

| レベル | 自動化 | 責任 |
|--------|--------|------|
| 単体テスト | 必須 | 開発者 |
| 結合テスト | 推奨 | 開発者+QA |
| システムテスト | 推奨 | QA |
| 受入テスト | 手動 | 顧客+QA |

## リスクベーステスト

| リスクレベル | テスト強度 |
|--------------|-----------|
| Critical | 網羅的（分岐100%） |
| High | 重点的（境界値重点） |
| Medium | 標準 |
| Low | Smoke |

## テスト技法

- ブラックボックス: 同値分割、境界値、状態遷移
- ホワイトボックス: 分岐、条件、MC/DC
- AIテスト: 敵対的、ロバスト性

## AI自動化

- Test Agentによるテスト生成
- 回帰テスト自動化
- カバレッジ分析自動化

Previous
← 03_CODE_QUALITY.md

Next
→ 05_REVIEW_QUALITY.md

AI Engineering OS First Edition
Part V — Quality
Chapter 04 — Test Strategy

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
