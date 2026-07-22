---
title: Requirements Engineering
chapter: 03_PROCESS
order: 02
version: 1.0.0
edition: First Edition
status: Public
---

# Requirements Engineering

## 要求分類

| 種別 | 説明 | 例 |
|------|------|-----|
| 機能要求 | システムが提供する機能 | CANメッセージ受信、AI推論実行 |
| 非機能要求 | 品質属性 | レイテンシ < 10ms、可用性 99.95% |
| 安全要求 | 安全関連 | ASIL-B対応、フェールセーフ動作 |
| セキュリティ要求 | セキュリティ | セキュアブート、暗号化通信 |

## 要求工学プロセス

```mermaid
graph LR
    A[要求収集] --> B[要求分析]
    B --> C[要求仕様化]
    C --> D[要求検証]
    D --> E[要求管理]
    E --> A
```

## 追跡性

| ID | 要求 | 設計 | コード | テスト |
|----|------|------|--------|--------|
| REQ-001 | CAN受信 | DES-001 | src/can/ | test_can_001 |
| REQ-002 | AI推論 | DES-002 | src/ai/ | test_ai_001 |

## AI支援

- Design Agent: 要求整理、重複検出
- Review Agent: 要求の完全性・一貫性チェック
- Knowledge Agent: 過去プロジェクトの類似要求検索

Previous
← 01_PROCESS_OVERVIEW.md

Next
→ 03_DESIGN_PROCESS.md

AI Engineering OS First Edition
Part III — Process
Chapter 02 — Requirements Engineering

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
