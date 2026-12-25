import globals from "globals";
import js from "@eslint/js";
import react from "eslint-plugin-react";
import prettier from "eslint-config-prettier";

export default [
  js.configs.recommended,
  react.configs.flat.recommended,
  react.configs.flat["jsx-runtime"],
  prettier,
  {
    files: ["**/*.js", "**/*.jsx"],
    languageOptions: {
      globals: { ...globals.node, ...globals.browser },
      ecmaVersion: "latest",
      sourceType: "module",
      parserOptions: { ecmaFeatures: { jsx: true } },
    },
    settings: { react: { version: "detect" } },
    rules: { "react/prop-types": 0 },
  },
  {
    files: ["test/javascript/**/*.js", "test/javascript/**/*.jsx"],
    languageOptions: {
      globals: { describe: "readonly", test: "readonly", it: "readonly", expect: "readonly", vi: "readonly" },
    },
  },
];
