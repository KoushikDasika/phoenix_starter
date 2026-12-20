import fs from "node:fs";
import path from "node:path";
import { createRequire } from "node:module";
import plugin from "tailwindcss/plugin";

// Adds a hero-<name> class per icon, which is what <.icon name="hero-..."> uses.
const require = createRequire(import.meta.url);
const root = path.dirname(require.resolve("heroicons/package.json"));

const styles = [
  ["", "24/outline", "spacing.6"],
  ["-solid", "24/solid", "spacing.6"],
  ["-mini", "20/solid", "spacing.5"],
  ["-micro", "16/solid", "spacing.4"],
];

export default plugin(({ matchComponents, theme }) => {
  const values = {};

  for (const [suffix, dir, size] of styles) {
    for (const file of fs.readdirSync(path.join(root, dir))) {
      if (!file.endsWith(".svg")) continue;
      const name = path.basename(file, ".svg") + suffix;
      values[name] = { name, file: path.join(root, dir, file), size };
    }
  }

  matchComponents(
    {
      hero: ({ name, file, size }) => {
        const svg = fs.readFileSync(file, "utf8").replace(/\r?\n/g, "");
        return {
          [`--hero-${name}`]: `url('data:image/svg+xml;utf8,${encodeURIComponent(svg)}')`,
          "-webkit-mask": `var(--hero-${name})`,
          mask: `var(--hero-${name})`,
          "mask-repeat": "no-repeat",
          "background-color": "currentColor",
          "vertical-align": "middle",
          display: "inline-block",
          width: theme(size),
          height: theme(size),
        };
      },
    },
    { values },
  );
});
