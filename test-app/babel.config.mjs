import { fileURLToPath } from "node:url";
import { buildMacros } from "@embroider/macros/babel";

/**
 * Both are set by the scenarios in .try.mjs
 */
const isCompat = Boolean(process.env.ENABLE_COMPAT_BUILD);
const needsElement = Boolean(process.env.POLYFILL_ELEMENT);

const macros = isCompat ? await compatMacros() : buildMacros();

async function compatMacros() {
  // Only the scenarios in .try.mjs install it
  // eslint-disable-next-line n/no-missing-import
  const { babelCompatSupport, templateCompatSupport } = await import("@embroider/compat/babel");

  return { babelMacros: babelCompatSupport(), templateMacros: templateCompatSupport() };
}

export default {
  plugins: [
    ...(needsElement ? ["ember-element-helper/babel-plugin"] : []),
    [
      "@babel/plugin-transform-typescript",
      {
        allExtensions: true,
        onlyRemoveTypeImports: true,
        allowDeclareFields: true,
      },
    ],
    [
      "babel-plugin-ember-template-compilation",
      {
        enableLegacyModules: [
          "ember-cli-htmlbars",
          "ember-cli-htmlbars-inline-precompile",
          "htmlbars-inline-precompile",
        ],
        transforms: [...macros.templateMacros],
      },
    ],
    [
      "module:decorator-transforms",
      {
        runtime: {
          // requires package.json#exports

          import: fileURLToPath(import.meta.resolve("decorator-transforms/runtime-esm")),
        },
      },
    ],
    [
      "@babel/plugin-transform-runtime",
      {
        absoluteRuntime: import.meta.dirname,
        useESModules: true,
        regenerator: false,
      },
    ],
    ...macros.babelMacros,
  ],

  generatorOpts: {
    compact: false,
  },
};
