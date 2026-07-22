---
title: Review Process
chapter: 03_PROCESS
order: 05
version: 1.0.0
edition: First Edition
status: Public
---

# Review Process

## レビュー種類

| 種別 | 対象 | 目的 |
|------|------|------|
| 設計レビュー | 設計書 | 構造・インターフェースの検証 |
| コードレビュー | ソースコード | 品質・規約・ロジックの検証 |
| テストレビュー | テスト仕様 | 網羅性・妥当性の検証 |
| ADRレビュー | 決定記録 | 判断根拠の検証 |

## レビュープロセス

```mermaid
graph LR
    A[作成] --> B[自己チェック]
    B --> C[AIレビュー]
    C --> D[ピアレビュー]
    D --> E[承認]
    E --> F[反映]
```

## チェックリスト

### コードレビューチェックリスト

- [ ] コーディング規約準拠
- [ ] エラーハンドリング完備
- [ ] メモリリークなし
- [ ] スレッド安全性確認
- [ ] 単体テスト追加

## AIレビュー活用

- Review Agent: 自動チェックリスト照合
- Knowledge Agent: 過去類似欠陥の検索
- Decision Support Agent: リスク評価

Previous
← 04_IMPLEMENTATION_PROCESS.md

Next
→ 06_TEST_PROCESS.md

AI Engineering OS First Edition
Part III — Process
Chapter 05 — Review Process

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
