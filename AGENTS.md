# Development

- Use English for code, comments, and documentation.
- Keep the sample minimal. Its purpose is to show how `leanfran/vite`
  (`unplugin`) compiles `.lean` imports for Vite and Vitest, and how
  `tsconfig.json` content mappers type-check the same imports with TypeScript 7.1.
- `src/` must pass `tsc --runExternalCode --noEmit`, Vitest, and the Vite build
  without warnings.
- `examples/BrokenProof.lean` must keep its deliberate proof error. When you edit
  it, update the expected output in `scripts/check-broken.mjs` and `README.md`.
- Keep the `leanfran` version in `package.json` equal to the `lean-leanfran`
  revision `v0.33.0` in `flake.nix`, and keep Lean `4.37.1` in `lean-toolchain`
  equal to the `lean4` package selected by the flake.
- After changing `uses:` in a workflow, run `gh actions-lock --no-interactive`.
- Run `nix develop --command make check`, `nix build`, and `nix run .` before
  landing a change.
