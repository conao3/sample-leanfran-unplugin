<p align="center"><img src="docs/assets/banner.png" alt="sample-leanfran-unplugin: Bundle and test .lean files directly in Vite and Vitest" width="880"></p>
<p align="center"><strong>Bundle and test .lean files directly in Vite and Vitest</strong></p>
<p align="center"><a href="https://github.com/conao3/sample-leanfran-unplugin/actions/workflows/ci.yml"><img src="https://github.com/conao3/sample-leanfran-unplugin/actions/workflows/ci.yml/badge.svg?branch=master" alt="CI"></a> <a href="LICENSE"><img src="https://img.shields.io/github/license/conao3/sample-leanfran-unplugin" alt="License: Apache-2.0"></a> <a href="lean-toolchain"><img src="https://img.shields.io/badge/Lean-v4.37.1-blue" alt="Lean v4.37.1"></a> <a href="package.json"><img src="https://img.shields.io/badge/npm%20leanfran-v0.33.0-blue" alt="npm leanfran v0.33.0"></a> <a href="https://github.com/conao3/sample-leanfran-unplugin/stargazers"><img src="https://img.shields.io/github/stars/conao3/sample-leanfran-unplugin?style=flat" alt="GitHub stars"></a></p>
<p align="center"><a href="#quick-start">Quick start</a> | <a href="#concrete-diagnostics">Diagnostics</a> | <a href="#development">Development</a> | <a href="#license">License</a></p>
<h1>sample-leanfran-unplugin</h1>

TypeScript 7.1 Content Mappers let `tsc` and editors type-check a direct
`import { twice } from "./Domain.lean"`, jump to `.lean` definitions, and show
Lean errors as diagnostics. Content Mappers only supply virtual types; they do
not emit runtime JavaScript.

`leanfran/vite` (`unplugin`) compiles `.lean` imports with source maps during
Vite builds, dev HMR, and Vitest runs. The same `.lean` files feed both
TypeScript 7.1 and the runtime, so the bundled JavaScript does not fall behind
Lean edits.

## Quick start

With Nix:

```bash
git clone https://github.com/conao3/sample-leanfran-unplugin.git
cd sample-leanfran-unplugin
nix develop --command make check
nix run .
```

With `elan` and `pnpm`:

```bash
elan default leanprover/lean4:v4.37.1
pnpm install
pnpm exec leanfran setup
pnpm test
pnpm run build
pnpm start
```

`pnpm exec leanfran setup` downloads the prebuilt compiler binaries on Linux and
macOS. The project requires Lean `4.37.1`, selected by `lean-toolchain` for
builds and by `elan default` for the TypeScript 7.1 Content Mapper.

`nix run .` and `pnpm start` print:

```text
twice(21) = 42
applyDiscount(2000, { rate: 15 }) = 1700
validate({ rate: 120 }): Discount.le_hundred: rate ≤ 100
```

`src/Domain.lean` proves `twice`, `Discount`, and `applyDiscount`.
`src/main.ts` and `test/domain.test.ts` import the `.lean` file directly, and
`vite.config.ts` registers `leanfran()`.

## Concrete diagnostics

`make demo-broken` builds `examples/broken-entry.ts` with Vite and `leanfran()`.
The intentionally broken `rfl` proof in `examples/BrokenProof.lean` stops the
build at the Lean source location:

```text
[leanfran] examples/BrokenProof.lean:5:0: Not a definitional equality: the conclusion should be an equality, but is `x.le (twice x)`
examples/BrokenProof.lean:5:45: Type mismatch
  rfl
has type
  ?m.4 = ?m.4
but is expected to have type
  x ≤ twice x
```

`pnpm exec tsc --runExternalCode --noEmit` (also part of `make check`) type-checks
`src/main.ts` and `test/domain.test.ts` through the TypeScript 7.1 Content
Mapper in `tsconfig.json`:

```json
"contentMappers": [{ "package": "leanfran" }]
```

The command exits 0 with no diagnostics for the valid project. Lean errors in
edited `.lean` files are reported at their source line and column as `Lean101`,
and the Vite build fails at the same source location until the proof is fixed.

## Development

```sh
nix develop --command make check
nix flake check
nix build
nix run .
```

## License

Copyright conao3. Licensed under the [Apache License 2.0](LICENSE).
