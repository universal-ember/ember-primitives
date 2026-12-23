import { fileURLToPath } from "node:url";
import { buildMacros } from "@embroider/macros/babel";

const macros = buildMacros();

/**
 * Set by the scenarios in .try.mjs
 */
const needsElement = Boolean(process.env.POLYFILL_ELEMENT);

export default {
  plugins: [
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
        transforms: [
          ...(needsElement ? ["ember-element-helper/template-transform"] : []),
          ...macros.templateMacros,
        ],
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
