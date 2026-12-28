---
name: fastapi-python
description: Conventions and failure modes for FastAPI and async Python APIs. Use when writing, reviewing, or refactoring FastAPI routes, dependency injection, Pydantic schemas, or async database access.
---

# FastAPI Python

Adapted from Mindrally/skills (Apache-2.0); rewritten against the official docs.

Check the installed FastAPI and Pydantic versions in the lockfile first. Follow the repo's existing layout and naming over anything here.

## Async

- A blocking call inside `async def` stalls every request on that worker. Use `async def` only when everything slow in it is awaited.
- With a sync-only library, declare the route or dependency as plain `def`: FastAPI runs it in a threadpool. That does not apply to helpers you call yourself; they run where they are called.
- CPU-heavy work goes to a worker process or queue, not the event loop.

## Routes and dependencies

- Declare parameters and dependencies with `Annotated[T, Depends(...)]`, and alias the ones you reuse.
- Give every route a return type or `response_model`. FastAPI filters the output to it, which keeps internal fields such as password hashes out of responses. Use separate input and output models.
- Routers parse, call a service, and return. Raise `HTTPException` at the HTTP edge, not in repositories.
- Guard clauses first, happy path last.

## Shared resources

- Create engines, pools and HTTP clients once per process, not per request. FastAPI 0.166+: `Depends(fn, scope="lifespan")`, with cleanup after `yield`. Older versions, or an app that already has a handler: `FastAPI(lifespan=...)`. `@app.on_event` is deprecated.
- One database session per request, from a `yield` dependency. An `AsyncSession` is not safe to share between concurrent tasks.

## Pydantic v2

- Parse JSON with `model_validate_json(raw)`, not `model_validate(json.loads(raw))`.
- Build a `TypeAdapter` once at module level, not inside a function.

## Verification

- The repo's type check and API tests pass.
- Each changed route was called once with valid input and once with input that must be rejected; report both status codes.
- For latency work, load `performance-optimization` and measure before changing code.
