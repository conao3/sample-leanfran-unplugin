import leanfran from "leanfran/vite"
import { defineConfig } from "vite"

export default defineConfig({
  plugins: [leanfran()],
  build: {
    target: "es2022",
    outDir: "dist",
    lib: {
      entry: "./src/main.ts",
      formats: ["es"],
      fileName: () => "main.mjs",
    },
    rollupOptions: {
      external: [/^node:/],
    },
  },
})
