# What We Learned — Actionable OpenMinion `0.1.24` Product Feedback

1. **Local-first inspectability is OpenMinion 0.1's strongest differentiator.**
   Bootstrapping a self-contained SQLite runtime (`home_root`/`data_root`), inspecting `runtime_posture()`, enforcing `READ_ONLY` vs. `WRITE_SAFE` risk classes via `ActionPolicy`, and streaming typed `TurnChunk` events through `APIRuntime` made building a deterministic, auditable engineering workflow straightforward without black-box magic.

2. **`subagent()` should inherit `parent.agent_id` (tracked in `openminion/openminion` Issue #949 / PR #972).**
   - *Observed:* `subagent(parent, ...)` in `src/openminion/api/handoff.py:250-321` omits `agent_id` when constructing the child `Agent`. Any app running on a non-default profile (e.g. `triage-cortensor-portal` or `examples/sdk/delegation.py --agent reviewer`) silently falls back to the default profile inside child subagents.
   - *Actionable fix:* Pass `agent_id=parent.agent_id` directly inside `subagent()` (the owner accepts an existing `Agent`, whose `agent_id` field is always present; no `getattr(..., None)` fallback needed). Filed upstream as `openminion/openminion` Issue `#949` and addressed in PR `#972` (`Refs #949`).

3. **Structured-output recovery should scan all decodable JSON objects, not just the first `{...}`.**
   - *Observed:* `Agent._coerce_output()` (`src/openminion/api/agent.py:253-278`) calls `_extract_json_object(text)` and stops at the *first* `{...}` span. Coding/triage models routinely quote an inline dict in prose (e.g., `Reproduced with {"debug": true}`) before emitting the final JSON block, triggering avoidable `AgentOutputValidationError`s.
   - *Actionable fix:* Iterate over top-level decodable JSON object spans (`_iter_json_objects(text)`) and return the schema-valid match.

4. **Tool argument validation should preserve explicit `None` values.**
   - *Observed:* `execute_tool_spec_call()` dumps validated Pydantic args with `parsed.model_dump(exclude_none=True)`, which silently replaces an explicit `None` argument with a non-`None` Python default (e.g. `max_results: int | None = 10`).
   - *Actionable fix:* Preserve keys present in `parsed.model_fields_set`.

5. **Peer `Handoff` should propagate active turn controls (`cancel_event`, `timeout_seconds`, `approval_callback`).**
   - *Observed:* `build_delegate_tool()` calls `handoff.target.run(message)` with no kwargs, so parent deadlines, cancellation events, and `approval_callback` hooks stop at the handoff boundary.
   - *Actionable fix:* Propagate active turn controls via a `ContextVar` so `Handoff` matches `API_COMPATIBILITY.md`'s nested-cancellation contract.

6. **Default `default_channel` to `"console"` in `AgentProfileConfig` / `GatewayService`.**
   - *Observed:* Hand-writing a minimal `agents.json` profile without `"default_channel": "console"` fails at `GatewayService` with `inbound authenticity denied (reason=invalid_channel, mode=warn)`.
   - *Actionable fix:* Default blank `default_channel` to `"console"` (or document it in `README.md`'s minimal snippet).

> Full minimal reproductions, exact file/line citations, and ready-to-apply unified patch diffs are in [`UPSTREAM-SDK-FINDINGS.md`](UPSTREAM-SDK-FINDINGS.md) and verified by [`tests/test_upstream_sdk_findings.py`](tests/test_upstream_sdk_findings.py).
