import path from "node:path";
import { defineConfig } from "vitest/config";

// Separate from vite.config.js on purpose: the live_react plugin exits with
// status 0 when stdin closes, which would hide failing tests in CI.
export default defineConfig({
  resolve: { alias: { "@": path.resolve(import.meta.dirname, "islands") } },
});
