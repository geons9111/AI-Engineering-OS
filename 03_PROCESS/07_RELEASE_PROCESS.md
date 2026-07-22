---
title: Release Process
chapter: 03_PROCESS
order: 07
version: 1.0.0
edition: First Edition
status: Public
---

# Release Process

## 品質ゲート

```mermaid
graph LR
    A[ビルド] --> B{静的解析OK?}
    B -->|Yes| C{テスト通過?}
    B -->|No| D[修正]
    C -->|Yes| E{レビュー承認?}
    C -->|No| D
    E -->|Yes| F[パッケージング]
    E -->|No| D
    F --> G[リリース]
```

| ゲート | 条件 |
|--------|------|
| G1 | 静的解析0警告 |
| G2 | 単体テストカバレッジ > 80% |
| G3 | 結合テスト全件通過 |
| G4 | セキュリティスキャン合格 |
| G5 | ADR・設計書の更新確認 |

## ビルド・パッケージング

- CI: GitHub Actions / GitLab CI
- ビルド: Yocto / CMake
- アーティファクト: バイナリ + SBoM + 署名

## OTAリリース

1. デルタパッケージ生成
2. ステージング環境検証
3. カナリアリリース
4. 全車両展開
5. モニタリング

Previous
← 06_TEST_PROCESS.md

Next
→ 08_CHANGE_MANAGEMENT.md

AI Engineering OS First Edition
Part III — Process
Chapter 07 — Release Process

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
