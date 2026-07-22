---
title: Test Agent
chapter: 04_AI_HARNESS
order: 04
version: 1.0.0
edition: First Edition
status: Public
---

# Test Agent

## テスト支援機能

| 機能 | 説明 |
|------|------|
| テスト計画生成 | 要求からテスト計画を作成 |
| テストケース生成 | コードから自動生成 |
| カバレッジ分析 | 未カバー箇所の特定 |
| 異常検知 | 回帰テストの自動判定 |

## テスト生成プロセス

```mermaid
graph LR
    A[コード/要求] --> B[Test Agent]
    B --> C[テストケース生成]
    C --> D[テスト実行]
    D --> E[カバレッジレポート]
    E --> F[不足箇所特定]
    F --> B
```

## カバレッジ目標

| レベル | 目標 |
|--------|------|
| 分岐カバレッジ | > 80% |
| MC/DC | 安全関連コード100% |
| 変更コード | 100% |

## AIテスト自動化

- プロパティベーステスト生成
- 敵対的テストケース生成
- テストデータ自動生成（境界値、異常値）

Previous
← 03_REVIEW_AGENT.md

Next
→ 05_OPS_AGENT.md

AI Engineering OS First Edition
Part IV — AI Harness
Chapter 04 — Test Agent

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
