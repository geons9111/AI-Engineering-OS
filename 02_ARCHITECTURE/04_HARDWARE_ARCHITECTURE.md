---
title: Hardware Architecture
chapter: 02_ARCHITECTURE
order: 04
version: 1.0.0
edition: First Edition
status: Public
---

# Hardware Architecture

## NXP i.MX95 ベース構成

```mermaid
graph TB
    A[NXP i.MX95 B0] --> B[Arm Cortex-A55 x4]
    A --> C[Arm Cortex-M33 x2]
    A --> D[NPU]
    A --> E[GPU]
    B --> F[DDR5]
    B --> G[eMMC/SD]
    C --> H[CAN FD x4]
    C --> I[GPIO/ADC/PWM]
    A --> J[Ethernet TSN]
```

## コンピューティングドメイン

| ドメイン | コア | 用途 |
|----------|------|------|
| アプリケーションドメイン | Cortex-A55 | AI推論、通信、OTA |
| リアルタイムドメイン | Cortex-M33 | 制御、安全監視 |

## 電源設計

- 入力: 12V/24V 車載電源
- レギュレータ: 多相DC-DC
- バックアップ: スーパーキャパシタ

## 熱設計

- 動作温度範囲: -40°C ~ +85°C
- ヒートシンク + 強制空冷
- 熱センサーによるスロットリング

## Digital Twin

QEMUベースの仮想i.MX95とCANoeシミュレーションを活用したDigital Twin環境を構築します。

```mermaid
graph TB
    A[実機 i.MX95] -->|データ同期| B[Digital Twin]
    B --> C[QEMU]
    B --> D[CANoe]
    B --> E[HILテストベッド]
```

Previous
← 03_SOFTWARE_ARCHITECTURE.md

Next
→ 05_AI_MODEL_ARCHITECTURE.md

AI Engineering OS First Edition
Part II — Architecture
Chapter 04 — Hardware Architecture

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
