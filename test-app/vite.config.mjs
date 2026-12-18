import { ember, extensions } from "@embroider/vite";

import { babel } from "@rollup/plugin-babel";
import { defineConfig } from "vite";

export default defineConfig(() => ({
  define: {
    /**
     * CI runs the suite a second time
     * with `EMBER_PRIMITIVES_ANCHOR_POSITIONING=true`.
     */
    "import.meta.env.EMBER_PRIMITIVES_ANCHOR_POSITIONING": JSON.stringify(
      process.env.EMBER_PRIMITIVES_ANCHOR_POSITIONING === "true",
    ),
  },
  plugins: [
    ember(),
    babel({
      babelHelpers: "runtime",
      extensions,
    }),
  ],
}));
