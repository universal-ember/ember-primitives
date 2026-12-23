import { Addon } from "@embroider/addon-dev/rollup";

import { babel } from "@rollup/plugin-babel";
import copy from "rollup-plugin-copy";

const addon = new Addon({
  srcDir: "src",
  destDir: "dist",
});

const extensions = [".js", ".ts", ".gts", ".gjs", ".hbs", ".json"];

export default {
  output: addon.output(),
  plugins: [
    addon.publicEntrypoints(["**/*.js"], {
      exclude: [
        "*/**/index.*",
        /**
         * These globs are because we have better entrypoints
         */
        "test-support/*",
        "floating-ui/*",
        "components/-private/*",
        "components/accordion/*",
        "components/rating/*",
        "components/zoetrope/*",
        "components/one-time-password/*",
        "components/file-drop/*",
        "components/resizable/*",
        "components/slider/*",
        "viewport/*",

        /**
         * Internal modules, also blocked in package.json#exports.
         * They must be bundled, not emitted at these paths, because Embroider
         * resolves an addon's relative imports through its exports.
         */
        "-private.*",
        "narrowing.*",
        "type-utils.*",
        "utils.*",
      ],
    }),
    // Services are the only thing we can't rely on auto-import
    // handling for us.
    addon.appReexports(["services/**/*.js"]),
    addon.dependencies(),
    babel({ extensions, babelHelpers: "inline" }),
    addon.gjs(),
    addon.keepAssets(["**/*.css"]),
    addon.declarations(
      "declarations",
      "pnpm ember-tsc --declaration --declarationDir declarations",
    ),
    addon.clean(),
    copy({
      targets: [
        { src: "../README.md", dest: "." },
        { src: "../LICENSE.md", dest: "." },
      ],
    }),
  ],
};
