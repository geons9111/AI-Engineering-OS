---
title: System Architecture
chapter: 02_ARCHITECTURE
order: 02
version: 1.0.0
edition: First Edition
status: Public
---

# System Architecture

## システム境界

Kubot GCUは、以下の外部システムと連携します。

```mermaid
graph TB
    A[Kubot GCU] --> B[CANネットワーク]
    A --> C[センサ群]
    A --> D[アクチュエータ群]
    A --> E[クラウドゲートウェイ]
    A --> F[診断ツール]
```

## 構成要素

| 要素 | 説明 | 技術 |
|------|------|------|
| 制御エンジン | リアルタイム制御 | C/C++, RTOS |
| AI推論エンジン | 画像認識・異常検知 | ONNX Runtime, NPU |
| 通信スタック | CAN/Ethernet | SocketCAN, TSN |
| 診断モジュール | 自己診断・ログ | UDS, DLT |
| OTAマネージャ | ソフトウェア更新 | delta update |

## インターフェース

| インターフェース | プロトコル | 帯域 |
|------------------|-----------|------|
| 車両内部 | CAN-FD | 2 Mbps |
| センサ | Ethernet | 1 Gbps |
| クラウド | MQTT/HTTPS | 4G/5G |
| 診断 | UDS over CAN | 500 kbps |

## 状態遷移図

```mermaid
stateDiagram-v2
    [*] --> 初期化
    初期化 --> 待機 : 自己診断OK
    初期化 --> 診断モード : 異常検出
    待機 --> 運転中 : 開始指令
    運転中 --> 待機 : 停止指令
    運転中 --> 診断モード : 異常検出
    診断モード --> 初期化 : リセット
```

Previous
← 01_ARCHITECTURE_OVERVIEW.md

Next
→ 03_SOFTWARE_ARCHITECTURE.md

AI Engineering OS First Edition
Part II — Architecture
Chapter 02 — System Architecture

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
