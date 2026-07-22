---
title: AI Harness Overview
chapter: 04_AI_HARNESS
order: 01
version: 1.0.0
edition: First Edition
status: Public
---

# AI Harness Overview

## Harness構成

```mermaid
graph TD
    A[AI Harness Engine] --> B[Design Agent]
    A --> C[Review Agent]
    A --> D[Test Agent]
    A --> E[Ops Agent]
    A --> F[Knowledge Agent]
    A --> G[Decision Support Agent]

    B --> H[Shared Knowledge Base]
    C --> H
    D --> H
    E --> H
    F --> H
    G --> H
```

## 6Agent概要

| Agent | 役割 | 対応プラットフォーム |
|-------|------|---------------------|
| Design Agent | 設計支援 | Copilot, ChatGPT, Claude |
| Review Agent | レビュー支援 | Copilot, Claude, Gemini |
| Test Agent | テスト支援 | Copilot, ChatGPT |
| Ops Agent | 運用支援 | ChatGPT, Claude |
| Knowledge Agent | 知識管理 | ChatGPT, Gemini |
| Decision Support Agent | 意思決定支援 | Claude, ChatGPT |

## 原則

1. Role-Based Assignment
2. Shared Knowledge Base
3. Human-in-the-Loop
4. Composable Architecture
5. Traceability

## 対応プラットフォーム

- GitHub Copilot / Copilot Chat
- ChatGPT / Claude / Gemini
- OpenAI Codex

Previous
← README.md

Next
→ 02_DESIGN_AGENT.md

AI Engineering OS First Edition
Part IV — AI Harness
Chapter 01 — AI Harness Overview

---
作成哲学: 本書はAIと人間の協調により作成されています。
検証方針: 各章の内容は、実際のプロジェクト適用とピアレビューを通じて継続的に改善されます。
---
