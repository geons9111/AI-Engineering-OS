---
title: Test Process
chapter: 03_PROCESS
order: 06
version: 1.0.0
edition: First Edition
status: Public
---

# Test Process

## テストピラミッド

```mermaid
graph TD
    A[受入テスト] --> B[システムテスト]
    B --> C[結合テスト]
    C --> D[単体テスト]
```

| レベル | 比率 | 自動化 |
|--------|------|--------|
| 単体テスト | 70% | 必須 |
| 結合テスト | 20% | 推奨 |
| システムテスト | 8% | 推奨 |
| 受入テスト | 2% | 手動 |

## リスクベーステスト

| リスク | 優先度 | テスト強度 |
|--------|--------|-----------|
| 安全関連 | 最高 | 網羅的 |
| 通信プロトコル | 高 | 境界値重点 |
| UI表示 | 中 | サンプリング |
| ログ出力 | 低 |  smoke |

## テスト技法

- ブラックボックステスト: 同値分割、境界値分析
- ホワイトボックステスト: 分岐カバレッジ、MC/DC
- AIテスト: 敵対的テスト、ロバスト性テスト

## AI自動化

- Test Agent: テストケース自動生成
- 回帰テスト自動実行
- カバレッジレポート自動生成

## 欠陥管理

| 重大度 | 対応期限 |
|--------|----------|
| Critical | 24時間 |
| High | 3日 |
| Medium | 1週間 |
| Low | 次スプリント |

Previous
← 05_REVIEW_PROCESS.md

Next
→ 07_RELEASE_PROCESS.md

AI Engineering OS First Edition
Part III — Process
Chapter 06 — Test Process

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
