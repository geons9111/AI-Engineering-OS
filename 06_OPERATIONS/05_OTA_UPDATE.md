---
title: OTA Update
chapter: 06_OPERATIONS
order: 05
version: 1.0.0
edition: First Edition
status: Public
---

# OTA Update

## OTAアーキテクチャ

```mermaid
graph TB
    A[クラウド] -->|署名付きパッケージ| B[エッジゲートウェイ]
    B -->|配信| C[Kubot GCU]
    C --> D[デュアルバンク]
    D --> E{A/B切替}
    E -->|成功| F[新バージョン]
    E -->|失敗| G[ロールバック]
```

## プロセス

| ステップ | 内容 |
|----------|------|
| 1. パッケージ作成 | デルタ生成、署名 |
| 2. ステージング | 検証環境でテスト |
| 3. カナリア | 少数台で展開 |
| 4. モニタリング | 健全性確認 |
| 5. 全展開 | 残りの車両へ |
| 6. 検証 | 最終確認 |

## 安全設計

- デュアルバンク（A/Bパーティション）
- 署名検証（ECDSA P-256）
- ロールバックカウンター
- 更新失敗時の自動復旧

Previous
← 04_PREDICTIVE_MAINTENANCE.md

Next
→ 06_INCIDENT_RESPONSE.md

AI Engineering OS First Edition
Part VI — Operations
Chapter 05 — OTA Update

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
