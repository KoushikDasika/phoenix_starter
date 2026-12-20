import path from "node:path";
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";
import tailwindcss from "@tailwindcss/vite";
import liveReact from "live_react/vite-plugin";

const mixEnv = process.env.MIX_ENV ?? "dev";

export default defineConfig(({ command, isSsrBuild }) => ({
  base: command === "build" ? "/assets" : undefined,
  publicDir: false,
  plugins: [react(), liveReact(), tailwindcss()],
  // Loopback only. config/dev.exs expects exactly this address.
  server: {
    host: "127.0.0.1",
    port: 5173,
    strictPort: true,
    fs: { allow: [".."] },
  },
  resolve: {
    alias: {
      // Do not name this folder "react": Vite would load it instead of the package.
      "@": path.resolve(import.meta.dirname, "islands"),
      "phoenix-colocated": path.resolve(
        import.meta.dirname,
        `../_build/${mixEnv}/phoenix-colocated`,
      ),
    },
    dedupe: ["react", "react-dom"],
  },
  // Packages linked from ../deps are not pre-bundled unless listed.
  optimizeDeps: {
    include: ["live_react", "phoenix", "phoenix_html", "phoenix_live_view"],
  },
  ssr: {
    // The production bundle runs from priv/, where node_modules is not available.
    noExternal: command === "build" ? true : ["live_react"],
  },
  build: {
    outDir: "../priv/static/assets",
    emptyOutDir: true,
    rollupOptions: isSsrBuild
      ? { output: { entryFileNames: "[name].mjs" } }
      : {
          input: path.resolve(import.meta.dirname, "js/app.js"),
          // phx.digest adds the hashes.
          output: {
            entryFileNames: "[name].js",
            chunkFileNames: "[name].js",
            assetFileNames: "[name][extname]",
          },
        },
  },
}));
