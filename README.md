# BirdCoach — Memory-Aware Deep Knowledge Tracing & Socratic Roleplay Tutor

End-to-end Spanish (L1=English, L2=Spanish, CEFR A1–B2) tutoring system combining a vectorised clickstream pipeline, a 40-D stateful GRU Deep Knowledge Tracing model (**Mini-Birdbrain**), hybrid FAISS + BM25 Grammar RAG, a Socratic roleplay tutor with a deterministic **CEFR Guardrail Critic**, and an async FastAPI WebSocket streaming server.

## Setup & Run
```cmd
python -m venv .venv && .venv\Scripts\activate
pip install -e ".[dev]" && python -m spacy download es_core_news_sm
python -m birdcoach.data.sample_data && python -m birdcoach.data.build
python -m birdcoach.models.trainer && python -m birdcoach.rag.index
pytest
```

## Architecture
- **Clickstream Pipeline (`birdcoach/data/`, `birdcoach/features/`)**: Vectorised Pandas (`groupby().diff()`, rolling leak-free `hesitation_z`, `error_streak`, `abandoned_session`, PyArrow/category dtypes).
- **Mini-Birdbrain (`birdcoach/models/`, `birdcoach/state/`)**: Packed-sequence GRU (`hidden=40`), dual query-conditioned heads (recall BCE + log² half-life Huber), temperature scaling, and `LearnerState(slots=True, frozen=True)`.
- **Grammar RAG (`birdcoach/rag/`)**: Multilingual Sentence-Transformers (`paraphrase-multilingual-MiniLM-L12-v2`) + FAISS cosine index + BM25 hybrid retrieval with CEFR filtering.
- **Socratic Agent & Guardrails (`birdcoach/agent/`, `birdcoach/core/`)**: Protocol-decoupled `ModelProvider` (`FakeProvider` for offline tests), 4-level code-owned `HintLadder`, `InjectionGuard`, `AnswerLeakGuard`, and spaCy-backed `CEFRGuardrailCritic`.
- **Serving (`birdcoach/api/main.py`)**: FastAPI `GET /v1/health`, `POST /v1/sessions`, and `WS /v1/tutor/{session_id}` token streaming.

## Verification Results
| Check | Result | Target |
| :--- | :--- | :--- |
| `mypy --strict birdcoach` | 0 errors (34 files) | 0 errors |
| `ruff check birdcoach tests` | All checks passed | 0 issues |
| `pytest` & Coverage | 17 passed · **97%** coverage | ≥ 80% |
| Banned Pandas patterns | 0 found | 0 |
| Padding-invariance & Overfit tests | Passed | Mandatory |
| CEFR A1 subjunctive block | Blocked (`action=rewrite`) | Blocked |
| Prompt injection block | Blocked (`error_type=off_topic`) | Blocked |
