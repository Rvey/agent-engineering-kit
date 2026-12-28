# Performance guards (learned from real incidents)

These eight rules exist because each one was violated in production first.
They are hard rules, not suggestions: agents reintroduce every one of these
bug classes by default unless the rule is in front of them. The examples are
React/TypeScript, but the classes generalize to any UI framework with
reactive effects, streaming data, or canvas rendering.

Agents get these through the `react-next-performance` skill. Put incidents of
your own in the skill or app that owns the stack; `AGENTS.md` keeps only rules
that apply to the whole repo.

---

## 1. No dep-less effects

**Rule:** Every effect has a complete dependency array. No
`useEffect(() => { ... })` without deps.

**The incident:** A mirror effect without a dep array fired on every frame of
a canvas drag, re-syncing state ~60×/second and stuttering the whole editor.

**How to spot it:** By default `react-hooks/exhaustive-deps` does not require
a dependency array on effects, so a clean lint run proves nothing here. Turn
the check on: `['error', { requireExplicitEffectDeps: true }]`
(eslint-plugin-react-hooks 7). Until it is on, reviewers look for effects with
no second argument.

**Fix:** Add the complete dep array. Use `[]` only when the effect reads no
reactive value.

## 2. No fresh-identity arrays/objects in dependency arrays

**Rule:** Never put a value in a dep array unless its identity is stable
across renders. Derive a scalar key first.

**The incident:** `useEffect(..., [filteredRuns])` re-ran on every render
because `.filter()` returns a new array each time — polling restarted
constantly and the UI flickered.

**Fix:** Hoist the derivation into a named const and depend on a scalar:

```ts
// bad: new array identity every render
useEffect(() => { ... }, [runs.filter(r => r.active)]);

// good: scalar key, and the effect reads only the key
const activeRunKey = runs.filter(r => r.active).map(r => r.id).join("|");
useEffect(() => {
  if (!activeRunKey) return;
  return startPolling(activeRunKey.split("|"));
}, [activeRunKey]); // reading `runs` here would be a missing dependency
```

For objects, keep the serialization in a named const with a comment — never
inline `JSON.stringify(obj)` in the dep array where reviewers can't see the
cost.

## 3. No `setState` per stream token / event / frame

**Rule:** Streaming data accumulates locally and commits once per chunk.
Never one state update per token, SSE event, or animation frame.

**The incident:** Chat streaming called `setMessages` per token. Every token
re-rendered the whole thread — hundreds of renders per reply — and long
conversations degraded until typing lagged.

**Fix:** Buffer into a local array/ref, flush on an interval or chunk
boundary, cap list growth (`slice(-N)`), and never stringify the full list
per render (render the tail only).

## 4. No synchronous storage I/O per update

**Rule:** No `localStorage.setItem` / file writes / network sync per state
update. If persistence is required, debounce it (≥500ms).

**The incident:** Chat history was persisted synchronously on every message
update. With streaming, that meant dozens of synchronous writes per reply, on
the main thread.

**Fix:** Persist debounced, skip non-visible placeholder content, and prefer
memory-only for ephemeral surfaces (a playground chat that resets on reload is
often the *correct* design).

## 5. No double `setState` for the same data in one flow

**Rule:** One owner per state per flow. If a fetcher sets state internally,
don't set it again after awaiting the fetcher.

**The incident:** A loader called `setRuns()` internally, then the caller
awaited it and called `setRuns()` again with the same data — two renders per
load, and a stale-closure race where the second write could clobber newer
data.

**Fix:** Pick the owner. Fetcher-owns-state means callers just `await`. If a
caller needs the data too, return it and let the caller set it once.

## 6. Hot-path callbacks must have stable identity

**Rule:** Handlers passed to canvas libraries, pollers, or memoized children
must not close over large arrays/objects. Read latest state through refs
updated in an effect.

**The incident:** `onConnect`/`onNodesChange` closed over the `nodes` array,
so the callbacks changed identity on every node change; the canvas
re-subscribed its handlers each time and mid-interaction updates were dropped.

**Fix:**

```ts
const nodesRef = useRef(nodes);
useLayoutEffect(() => { nodesRef.current = nodes; }, [nodes]); // never write refs during render
const onConnect = useCallback((c) => {
  // read nodesRef.current here (event time), not nodes
}, []);                                       // stable identity
```

## 7. Polling timers depend on `[id, booleanFlag]`

**Rule:** Selecting an item must not reset its polling interval. The tick
reads the latest selection without depending on it.

**The incident:** The poll effect depended on `selectedRunId`, so clicking
between runs tore down and re-created the interval every time — up to a full
poll delay of dead time per click, and a request storm when clicking quickly.

**Fix:** Deps: the resource id and a boolean "active" flag. Put the tick in
`useEffectEvent` (React 19.2+) so it reads the latest selection without
restarting the timer. On older React, read a ref that an effect updates.

## 8. Projections return input identity when there is no work

**Rule:** Derived collections return the original reference when nothing
changed and clone only the items that changed.

**The incident:** A `displayNodes` projection always `.map`'d a fresh array.
React Flow re-rendered every node on every keystroke in an unrelated inspector
field.

**Fix:**

```ts
if (issues.length === 0 && overlay === null) return nodes; // identity
return nodes.map(n => (changed.has(n.id) ? { ...n, data: ... } : n));
```

Canvas specifics and the PR checklist live in
`.agents/skills/react-next-performance/SKILL.md`.
