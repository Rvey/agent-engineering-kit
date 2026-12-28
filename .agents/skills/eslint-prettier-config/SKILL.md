---
name: eslint-prettier-config
description: Configures ESLint and Prettier for consistent code quality with TypeScript, React, and modern best practices. Use when users request "ESLint setup", "Prettier config", "linting configuration", "code formatting", or "lint rules".
---

# ESLint & Prettier Configuration

Source: patricio0312rev/skills (MIT), rewritten for ESLint 10 flat config.

## Before changing anything

- Read the existing config, lockfile and CI lint command. Extend what is there; do not swap linters or package managers unless asked.
- ESLint 10 reads only flat config (`eslint.config.*`). If the repo has `.eslintrc*`, migrate it (https://eslint.org/docs/latest/use/configure/migration-guide), then delete it.
- Check peer ranges before installing (`npm view <pkg> peerDependencies`). Checked 2026-12: ESLint 10 needs Node 20.19+, 22.13+ or 24+; typescript-eslint 8 needs TypeScript <6.1, so do not install TypeScript 7 as `typescript` (alias recipe: https://nextjs.org/docs/app/api-reference/config/eslint#with-typescript-7); `eslint-plugin-react`, `-import` and `-jsx-a11y` declare support only up to ESLint 9.

## React + TypeScript (Vite or library)

```bash
npm i -D eslint @eslint/js globals typescript-eslint typescript@~6.0 eslint-plugin-react-hooks eslint-plugin-react-refresh eslint-config-prettier prettier
```

```js
// eslint.config.mjs
import js from '@eslint/js';
import globals from 'globals';
import { defineConfig, globalIgnores } from 'eslint/config';
import tseslint from 'typescript-eslint';
import reactHooks from 'eslint-plugin-react-hooks';
import { reactRefresh } from 'eslint-plugin-react-refresh';
import prettier from 'eslint-config-prettier/flat';

export default defineConfig([
  globalIgnores(['**/dist/**', '**/build/**', '**/coverage/**']),
  js.configs.recommended,
  // Config files and scripts run in Node; without this, no-undef rejects process and console.
  { files: ['**/*.{js,mjs,cjs}'], languageOptions: { globals: globals.node } },
  {
    files: ['**/*.{ts,tsx}'],
    extends: [
      tseslint.configs.recommendedTypeChecked,
      reactHooks.configs.flat.recommended,
    ],
    languageOptions: { parserOptions: { projectService: true } },
    rules: {
      '@typescript-eslint/no-unused-vars': ['error', { argsIgnorePattern: '^_', varsIgnorePattern: '^_' }],
      '@typescript-eslint/consistent-type-imports': 'error',
      // Also rejects effects with no dependency array at all.
      'react-hooks/exhaustive-deps': ['error', { requireExplicitEffectDeps: true }],
    },
  },
  { files: ['**/*.tsx'], extends: [reactRefresh.configs.vite()] },
  prettier, // last: turns off rules that conflict with Prettier
]);
```

Node/API project: the same file without the two React plugins, their imports, the `**/*.tsx` block, and the `react-hooks/exhaustive-deps` rule (a rule whose plugin is missing stops ESLint from loading).

## Next.js

`next lint` was removed in Next 16 and `next build` no longer lints, so CI must run `eslint` itself. `eslint-config-next` already bundles the React, hooks and Next rules; do not add those plugins again.

```js
// eslint.config.mjs
import { defineConfig, globalIgnores } from 'eslint/config';
import nextVitals from 'eslint-config-next/core-web-vitals';
import nextTs from 'eslint-config-next/typescript';
import prettier from 'eslint-config-prettier/flat';

export default defineConfig([
  ...nextVitals,
  ...nextTs,
  {
    files: ['**/*.{ts,tsx}'],
    rules: { 'react-hooks/exhaustive-deps': ['error', { requireExplicitEffectDeps: true }] },
  },
  prettier,
  globalIgnores(['.next/**', 'out/**', 'build/**', 'next-env.d.ts']),
]);
```

## Prettier

Commit a `.prettierrc` even if it is `{}`, so editors and CI agree. Set only options that differ from the defaults. Run Prettier as its own command, not through `eslint-plugin-prettier`. Put generated files in `.prettierignore`.

## Scripts

```json
{
  "lint": "eslint . --max-warnings 0",
  "format": "prettier --write .",
  "format:check": "prettier --check .",
  "typecheck": "tsc --noEmit"
}
```

## Pre-commit (optional; CI is the real gate)

Husky sets `core.hooksPath`, and so does the kit's `.agents/install-hooks.sh`. Use one: if `.githooks/` is active, add the staged-file command there instead of installing husky.

```json
"lint-staged": {
  "*.{ts,tsx}": ["eslint --fix --max-warnings 0", "prettier --write"],
  "*.{js,mjs,json,md,css}": "prettier --write"
}
```

## Adopting on an existing codebase

Keep the formatting-only commit separate from rule changes. The react-hooks 7 preset can report many new errors: fix them, or lower that one rule to `warn` with a comment naming the follow-up. Never turn off a rule only to get a green run.

## Verification

- `npx eslint --print-config src/<a real file>` shows the expected parser and rules.
- Add one deliberate violation (an unused variable, an effect with no deps), confirm lint fails, then remove it.
- `lint`, `format:check` and `typecheck` pass locally, and CI runs the same three commands.
