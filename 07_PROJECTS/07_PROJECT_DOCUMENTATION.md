---
title: Project Documentation
chapter: 07_PROJECTS
order: 07
version: 1.0.0
edition: First Edition
status: Public
---

# Project Documentation

## 文書体系

```
project/
├── 00_charter/           # 憲章
├── 01_requirements/      # 要求仕様
├── 02_design/            # 設計書
├── 03_adr/               # ADR
├── 04_reviews/           # レビュー記録
├── 05_tests/             # テスト仕様・結果
├── 06_operations/        # 運用手順書
└── 07_lessons-learned/   # 教訓
```

## AI役割

| 文書 | AI支援 |
|------|--------|
| 憲章 | テンプレート生成、過去類似検索 |
| 設計書 | ドラフト生成、図作成 |
| ADR | 自動生成、影響分析 |
| レビュー記録 | 自動記録、傾向分析 |
| テスト仕様 | 自動生成、カバレッジレポート |
| 運用手順書 | 自動生成、更新支援 |

## 管理ルール

- 全文書はMarkdown形式
- YAML Front Matter必須
- バージョン管理（Git）
- 承認ワークフロー

Previous
← 06_PROJECT_QUALITY_GATES.md

Next
→ 08_PROJECT_LESSONS_LEARNED.md

AI Engineering OS First Edition
Part VII — Projects
Chapter 07 — Project Documentation

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
