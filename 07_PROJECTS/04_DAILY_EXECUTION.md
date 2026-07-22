---
title: Daily Execution
chapter: 07_PROJECTS
order: 04
version: 1.0.0
edition: First Edition
status: Public
---

# Daily Execution

## 日次フロー

```mermaid
graph LR
    A[スタンドアップ] --> B[コーディング]
    B --> C[AIレビュー]
    C --> D[ピアレビュー]
    D --> E[テスト]
    E --> F[コミット]
    F --> G[日次レポート]
```

## スタンドアップ

| 項目 | 時間 |
|------|------|
| 昨日やったこと | 1分 |
| 今日やること | 1分 |
| ブロッカー | 1分 |

## AI日次支援

- 前日コミットの自動サマリー
- 本日予定タスクの提案
- ブロッカー解決の知見検索
- 日次レポート自動生成

## コーディングフロー

1. タスク受領
2. Design Agentで設計確認
3. 実装（Copilot支援）
4. Review Agentで自動レビュー
5. ピアレビュー
6. Test Agentでテスト実行
7. コミット・プッシュ

Previous
← 03_SPRINT_PLANNING.md

Next
→ 05_REVIEW_AND_RETROSPECTIVE.md

AI Engineering OS First Edition
Part VII — Projects
Chapter 04 — Daily Execution

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
