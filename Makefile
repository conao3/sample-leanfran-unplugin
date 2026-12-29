.PHONY: check build demo-broken
check: node_modules/.modules.yaml
	nix fmt -- --ci
	pnpm exec tsc --runExternalCode --noEmit
	pnpm exec vitest run
	pnpm exec vite build
	node dist/main.mjs
	node scripts/check-broken.mjs

build: node_modules/.modules.yaml
	pnpm exec vite build

demo-broken: node_modules/.modules.yaml
	node scripts/demo-broken.mjs

node_modules/.modules.yaml: package.json pnpm-lock.yaml pnpm-workspace.yaml
	pnpm install --frozen-lockfile
	touch $@
