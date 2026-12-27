# fsm
A self-contained StateMachine requiring 0 external dependencies to set up.

## Pros & Cons

| ✅ Pros | ⚠️ Cons |
| :--- | :--- |
| **Simple to set up** — Single drag-and-drop module (~60 lines) ready to use in seconds. | **Limited for large-scale projects** — Intentionally minimal; no nested/hierarchical states. |
| **Zero external dependencies** — Completely self-contained with no Signal or utility packages required. | **No built-in lifecycle hooks** — Does not include `onEnter`, `onExit`, or event signals out of the box. |
| **Strictly typed (`--!strict`)** — Full autocomplete and type safety in VS Code & Studio. | **Manual side effects** — Transition logic/events are handled externally in your own scripts. |

```
[dependencies]
fsm = "alyachan000/fsm@1.1.0"
```