---
title: Repository Guide
chapter: 00_START_HERE
order: 05
version: 1.0.0
edition: First Edition
status: Public
---

# Repository Guide

## ディレクトリ構成規約

```
project/
├── docs/               # 設計・仕様文書
├── adr/                # アーキテクチャ決定記録
├── src/                # ソースコード
├── tests/              # テスト
├── reviews/            # レビュー記録
├── lessons-learned/    # 教訓
├── operations/         # 運用記録
└── ai-knowledge/       # AI生成知見
```

## 命名規約

| 種別 | 規約 | 例 |
|------|------|-----|
| ADR | ADR-NNNN-タイトル | ADR-0001-memory-architecture |
| 設計書 | DESIGN-NNN-機能名 | DESIGN-001-can-controller |
| レビュー | REVIEW-YYYYMMDD-NNN | REVIEW-20260722-001 |

## 文書フォーマット

- Markdown (GitHub Flavored)
- YAML Front Matter必須
- Mermaidダイアグラム対応

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
