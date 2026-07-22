---
title: Software Architecture
chapter: 02_ARCHITECTURE
order: 03
version: 1.0.0
edition: First Edition
status: Public
---

# Software Architecture

## レイヤードアーキテクチャ

```mermaid
graph TD
    A[アプリケーション層] --> B[ミドルウェア層]
    B --> C[OS層]
    C --> D[HAL層]
```

### アプリケーション層

- 制御ロジック
- AI推論パイプライン
- 診断アプリケーション
- OTAクライアント

### ミドルウェア層

| コンポーネント | 役割 |
|---------------|------|
| 通信ミドルウェア | DDS/ROS2互換 |
| データ管理 | 時系列DB, ログ管理 |
| AI推論フレームワーク | ONNX Runtime, TensorRT Lite |
| セキュリティミドルウェア | 暗号化, 認証 |

### OS層

- Linux (Yocto-based) または RTOS
- リアルタイムパッチ適用
- コンテナランタイム (軽量)

### HAL層

- NXP i.MX95 BSP
- CANコントローラドライバ
- NPUドライバ
- GPIO/ADC/PWMドライバ

## 通信パターン

| パターン | 用途 | 実装 |
|----------|------|------|
| Pub/Sub | センサーデータ配信 | DDS |
| Request/Reply | 診断コマンド | gRPC over TCP |
| Event-driven | 異常通知 | コールバック |
| Pipeline | AI推論 | リングバッファ |

## 品質設計

- エラーハンドリング: 例外ではなくリターンコード
- メモリ管理: 静的割り当て優先
- 並行性: ロックフリー設計（可能な範囲で）

Previous
← 02_SYSTEM_ARCHITECTURE.md

Next
→ 04_HARDWARE_ARCHITECTURE.md

AI Engineering OS First Edition
Part II — Architecture
Chapter 03 — Software Architecture

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
