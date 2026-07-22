---
title: Code Quality
chapter: 05_QUALITY
order: 03
version: 1.0.0
edition: First Edition
status: Public
---

# Code Quality

## コーディング規約

| 項目 | 規約 |
|------|------|
| MISRA-C:2012 | 自動車用C言語規約 |
| CERT C | セキュアコーディング |
| 社内規約 | 命名・構造・コメント |

## 静的解析

| ツール | 目的 | 統合 |
|--------|------|------|
| cppcheck | 構文・簡易解析 | CI |
| PC-lint | MISRA準拠 | CI |
| Coverity | 高度欠陥検出 | ナイトリービルド |
| clang-tidy | コード規約 | ローカル/CI |

## AI支援

- Review Agent: リアルタイム品質チェック
- コードスメル検出
- リファクタリング提案
- セキュリティ脆弱性検出

## メトリクス

| メトリクス | 目標 | 測定 |
|-----------|------|------|
| 循環複雑度 | < 15 | lizard |
| コード重複率 | < 5% | jscpd |
| 関数長 | < 50行 | カスタム |
| ファイル長 | < 500行 | カスタム |

Previous
← 02_QUALITY_BY_DESIGN.md

Next
→ 04_TEST_STRATEGY.md

AI Engineering OS First Edition
Part V — Quality
Chapter 03 — Code Quality

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
