---
name: workflow-diagram
description: Generate Mermaid flowchart code for LLM agent workflows, data pipelines, and processes with consistent styling. Use when asked to visualize, diagram, chart, or plan a workflow. Triggers on words like flowchart, pipeline, architecture, orchestration, agent flow, decision tree, tool call.
---

# Workflow Diagram

## Overview
You MUST produce Mermaid flowchart code that renders without error on mermaid.live. Apply this skill whenever visualizing workflows, agent orchestration, data pipelines, or planning steps. Output a fenced ` ```mermaid ``` ` code block.

## Usage
Use this skill when:
- User asks to visualize, diagram, or chart any workflow or process
- Planning an implementation and a visual would clarify the steps
- Mapping LLM agent orchestration, tool usage, or multi-agent flows
- Creating decision trees, retry loops, or branching logic

## Core Concepts

### Rendering Safety
These rules prevent parse failures — the #1 cause of broken diagrams.

- You MUST quote any label containing spaces, parentheses, periods, colons, commas, or special characters: `A["Process Data (v2.1)"]`
- You MUST use valid arrows only: `-->`, `-.->`, `==>`. Never `->` or `--->` or `-- >`
- You MUST pair shape brackets exactly: `[(` needs `)]`, `((` needs `))`
- You MUST use alphanumeric node IDs with underscores only: `llm_judge` not `llm-judge`
- You MUST NOT put bare special characters in node IDs or labels — Mermaid's parser treats them as syntax tokens, causing silent render failures

### Visual Vocabulary

Grey is the default. Only apply semantic color to nodes that earn attention — if everything is colorful, nothing stands out.

| Role | Shape syntax | Fill | Stroke | Text |
|------|-------------|------|--------|------|
| LLM / Agent | `{"label"}` diamond | `#ede9fe` | `#8b5cf6` | `#4c1d95` |
| Process | `["label"]` rectangle | `#fef3c7` | `#f59e0b` | `#78350f` |
| Data Store | `[("label")]` cylinder | `#dbeafe` | `#60a5fa` | `#1e3a5f` |
| Output | `(["label"])` stadium | `#d1fae5` | `#34d399` | `#065f46` |
| Error | `["label"]` rectangle | `#fee2e2` | `#f87171` | `#7f1d1d` |
| De-emphasis | any shape | `#f3f4f6` | `#9ca3af` | `#4b5563` |

Derive `classDef` lines from this table. Only include defs you actually use. Apply via `class node1,node2 className`.

### Edges
- `-->` solid = primary data flow
- `-->|"label"|` = branching (Yes/No, Success/Fail)
- `-.->` dotted = LLM-to-tool reference, feedback loop, or secondary connection

### Layout & Subgraphs
- You MUST default to `flowchart LR` for pipelines; use `TB` only for hierarchical trees
- You MUST group related steps into subgraphs; number sequential stages: `subgraph S1["1- Ingestion"]`
- You MUST connect individual nodes across subgraphs, NOT subgraph-to-subgraph — node-level connections produce natural spacing
- You MUST quote subgraph titles containing spaces or special chars

### Storytelling Principles
- You MUST ensure every element earns its place. If removing a node, edge, or label loses no information, remove it
- ≤15 nodes per chart; split into multiple charts if larger
- ≤5 semantic colors per chart (excluding grey)
- You SHOULD add a brief comment above the mermaid block explaining what the diagram shows
- Use descriptive node IDs: `llm_judge` not `A`

## Validation & Rendering
After generating a diagram, you SHOULD validate and optionally render:
```bash
bash scripts/validate.sh <file.md|file.mmd>        # lint + render check
bash scripts/render.sh <file.md|file.mmd>           # export to PNG (default)
bash scripts/render.sh <file.md|file.mmd> svg       # export to SVG if needed
```

## Quick Reference
Full examples: see [references/examples.md](references/examples.md)
