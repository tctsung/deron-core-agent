# Examples

Each example demonstrates a distinct pattern. All verified with `@mermaid-js/mermaid-cli`.

## A — LR Pipeline with LLM Stages and Retry Loop
Pattern: sequential pipeline, subgraphs per stage, LLM diamonds with dotted tool refs, retry back-edge.
Layout tip: connect individual nodes across subgraphs (not subgraph-to-subgraph) for natural spacing.

```mermaid
flowchart LR
    src[("Live A20M\nWebpages (S3)")]

    subgraph Ingestion["Ingestion & Conversion"]
        html2md["HTML to Markdown\n(Tag-Specific)"]
    end

    subgraph Dedup["Deduplication"]
        redirect["Redirected Webpages"] --> hash["Normalized Hashing"] --> sim["Semantic Similarity (θ)"]
    end

    subgraph Judge["Qualitative Judge"]
        llm_judge{"LLM Judge"}
        reject_info["Reject Examples:\n• Error Pages\n• Transactional Pages\n• Registration/Login Forms\n• Catalog/Career Pages"]
        llm_judge -->|"Accepted"| reject_info
    end

    subgraph Refine["Text Refinement"]
        clean_tasks["Cleaning Tasks:\n• Remove Nav/Legal/Help\n• Standardize formatting\n• Inline Footnotes"]
        llm_proc{"LLM Markdown\nProcessor"}
        llm_val{"LLM Validator"}
        llm_proc -.-> clean_tasks
        llm_val -.-> clean_tasks
        llm_proc --> llm_val
        llm_val -->|"Fail (Retry)"| llm_proc
    end

    meta["Webpage Metadata:\n• Title\n• URL\n• Created & Updated Date\n• Rejected Reason\n• Languages"]
    cleaned(["Cleaned .md\n(Per webpage)"])
    kb[("Knowledge Base")]

    src --> html2md
    html2md --> redirect
    sim --> llm_judge
    llm_judge -->|"Extraction"| meta
    llm_judge --> llm_proc
    llm_val -->|"Success"| cleaned
    cleaned --> kb
    meta --> kb

    classDef llmNode fill:#ede9fe,stroke:#8b5cf6,color:#4c1d95
    classDef process fill:#fef3c7,stroke:#f59e0b,color:#78350f
    classDef dataStore fill:#dbeafe,stroke:#60a5fa,color:#1e3a5f
    classDef output fill:#d1fae5,stroke:#34d399,color:#065f46

    class src,kb dataStore
    class html2md,redirect,hash,sim,reject_info,clean_tasks,meta process
    class llm_judge,llm_proc,llm_val llmNode
    class cleaned output
```

## C — Simple Agent Tool-Call Loop (LangGraph-style)
Pattern: the canonical ReAct agent loop. LLM decides to call a tool or return a final answer. Dotted line = observation returned from tool to LLM.

```mermaid
flowchart LR
    start(["User Query"]) --> llm{"LLM Agent"}
    llm -->|"Tool Call"| tools["Tool Executor"]
    tools -.->|"Observation"| llm
    llm -->|"Final Answer"| output(["Response"])

    classDef llmNode fill:#ede9fe,stroke:#8b5cf6,color:#4c1d95
    classDef process fill:#fef3c7,stroke:#f59e0b,color:#78350f
    classDef output fill:#d1fae5,stroke:#34d399,color:#065f46

    class llm llmNode
    class tools process
    class start,output output
```

## B — TB Agent Orchestration with Numbered Stages
Pattern: hierarchical agents, circle metrics/config in grey, numbered subgraphs, dotted feedback loop.

```mermaid
flowchart TB
    subgraph S1a["1- Long-term Memory"]
        direction TB
        HL(("Historical Outputs"))
        EG(("Engagement Metrics"))
    end

    subgraph S1b["1- Constraints"]
        direction TB
        CF(("Hyperparameters"))
        CD(("Cooldown"))
        OV(("Human Override"))
    end

    subgraph S2["2- Subagents"]
        direction TB
        PA["a. Planning Agent"] --> CA["c. Content Agent"]
        AA["b. Action Agent"] --> CA
    end

    subgraph S3["3- Output"]
        direction TB
        AGT(("AGT Payload"))
        LOG(("Internal Logs"))
    end

    S1a --> S2
    S1b --> S2
    S2 --> S3
    S3 -.->|"append"| HL

    classDef llmNode fill:#ede9fe,stroke:#8b5cf6,color:#4c1d95
    classDef muted fill:#f3f4f6,stroke:#9ca3af,color:#4b5563

    class PA,AA,CA llmNode
    class HL,EG,AGT,LOG,CF,CD,OV muted
```
