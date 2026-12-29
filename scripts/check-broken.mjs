import { spawnSync } from "node:child_process"

const result = spawnSync(process.execPath, ["scripts/demo-broken.mjs"], { encoding: "utf8" })
if (result.error) throw result.error

const output = result.stdout + result.stderr
const expected = ["Not a definitional equality", "BrokenProof.lean"]
const matches = result.status !== 0 && expected.every((text) => output.includes(text))

if (!matches) {
  console.error("Expected the broken Lean proof to stop the Vite build:")
  for (const text of expected) console.error(`  ${text}`)
  console.error(`demo-broken exited with ${result.status}:\n${output}`)
  process.exit(1)
}
console.log("examples/BrokenProof.lean: Vite build failed at the Lean proof")
