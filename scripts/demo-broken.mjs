import { relative } from "node:path"
import { build } from "vite"
import leanfran from "leanfran/vite"

try {
  await build({
    configFile: false,
    logLevel: "silent",
    plugins: [leanfran()],
    build: {
      write: false,
      target: "es2022",
      lib: {
        entry: "examples/broken-entry.ts",
        formats: ["es"],
        fileName: () => "broken.mjs",
      },
    },
  })
} catch (error) {
  const root = process.cwd()
  const errors = Array.isArray(error?.errors) ? error.errors : []
  if (errors.length === 0) {
    const message = error instanceof Error ? error.message : String(error)
    console.error(message.replaceAll(`${root}/`, ""))
  }
  for (const item of errors) {
    const file = relative(root, item.loc?.file ?? item.id ?? "")
    const line = item.loc?.line ?? 1
    const column = item.loc?.column ?? 0
    const message = String(item.message ?? "")
      .replaceAll(`${root}/`, "")
      .split("\n")
      .map((line) => line.trimEnd())
      .join("\n")
      .trimEnd()
    console.error(`[${item.plugin ?? "leanfran"}] ${file}:${line}:${column}: ${message}`)
  }
  process.exitCode = 1
}
