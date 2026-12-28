---
name: react-next-performance
description: React 19 + Next.js performance patterns. Use when writing or reviewing client components, hooks, effects, memos, streaming UI, or canvas (React Flow) code. Covers effect hygiene, memo discipline, SSE batching, and storage I/O.
---

# React / Next.js Performance

## 1. Effects run — and re-run — more than you think

- Every `useEffect` MUST have a complete dep array. No bare `useEffect(() => {...})`
  (it fires after **every** render, including 60fps drag frames).
- Never put a fresh-identity array/object in deps (`filtered`, `runs`, `versions`).
  Derive a scalar first (`firstKey`, `hasActiveRun`, `versions.length`) and depend on that.
- Polling intervals: deps are `[id, booleanFlag]`, never the selected-item id if selecting shouldn't
  reset the timer. Put the tick in `useEffectEvent` (React 19.2+): it sees the latest values and stays out of
  the deps. Call it only from effects, never pass it as a prop, and don't use it to hide a real dependency.
  On older React, use a ref updated in an effect, never during render.
- Don't `setState` for the same data twice in one flow (e.g. a fetcher that already
  `setRuns` + another `setRuns` after awaiting it). One owner per state per flow.
- Prefer derived state and event handlers over effect chains (`react-hooks/set-state-in-effect` flags
  the common case). To sync prop → state, compute during render or reset with a `key` prop.

## 2. Hot-path handlers must have stable identity

- Callbacks passed to ReactFlow (`onConnect`, `onNodesChange`) or list items must NOT
  close over `nodes`/`edges` arrays. Mirror to a ref (`nodesRef`) updated in a layout effect, never during render, and read it inside the handler.
- `send`-style callbacks: keep `busy`/`input` out of deps via refs where the function
  is passed to memoized children.

## 3. Streaming (SSE) — batch, cap, defer

- NEVER `setState` per token/event in a loop. Accumulate into a local array, commit once per chunk.
- Cap unbounded growth: logs, messages (`slice(-N)`), and anything stringified for display.
- NEVER `JSON.stringify` + `localStorage.setItem` synchronously per update.
  Ephemeral surfaces (playgrounds, previews) are memory-only by design; if
  persistence is ever introduced, write debounced (≥500ms) and skip
  non-visible placeholder content.
- NEVER `JSON.stringify(allLogs)` per render for a debug tab — render the tail only.

## 4. Memo discipline

- Check first whether React Compiler is on (`reactCompiler: true` in `next.config`, or `babel-plugin-react-compiler`). If on: write new code without `useMemo`/`useCallback`/`memo`, except where a value is an effect dependency or profiling shows a need; leave existing memos in place. If off: the rules below apply.
- `useMemo` deps must be scalars or stable references. For array/object contents, hoist
  a key into a named const; never build it inline in the dep array.
- A memo that depends on `nodes` recomputes on every drag/keystroke. Keep the work
  inside proportional (single pass, early-out) and the output referentially stable
  when nothing relevant changed (return the input array unchanged when there's no work).

## 5. Canvas-heavy apps (React Flow)

- `displayNodes`-style projections must return the original array when there are no
  overlays, and only clone nodes that actually change.
- Typing in an inspector input calls `onUpdate` → `setNodes` → full canvas render.
  That's accepted, but the per-render work (coverage analysis, issue collection,
  variable sanitizing) must each be single-pass and memoized.
- Keep `nodeTypes`/`edgeTypes` module-level and wrap custom nodes in `React.memo`. Keep selection state separate from graph state. Turn on `onlyRenderVisibleElements` only for large graphs and measure it: it adds overhead.

## 6. Review checklist (apply to every React PR)

1. [ ] No dep-less `useEffect`. No array/object identity in deps without a scalar key.
2. [ ] No `setState` in a per-token / per-event / per-frame loop — batched?
3. [ ] No sync storage I/O or full-list `JSON.stringify` in render or per-update effects.
4. [ ] Hot callbacks (`onConnect`, pollers, SSE handlers) stable across renders?
5. [ ] The repo's web lint/type gate is clean (hooks rules enforced — zero
   warnings is the bar).
