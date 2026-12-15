/**
 * eslint.ai-slop.config.mjs - Drop-in ESLint Flat Config Rules Against AI Slop
 *
 * Copy or merge into your project's `eslint.config.mjs` during M06 STEP 1-2.
 * Targets: hallucinated/unused imports, `any` escape hatches, swallowed errors,
 * deep nesting, function bloat, and debug leftovers.
 */
export const aiSlopRules = {
  rules: {
    // 1. Hallucinated / Unused Imports & Variables
    "no-unused-vars": "off",
    "@typescript-eslint/no-unused-vars": [
      "error",
      { argsIgnorePattern: "^_", varsIgnorePattern: "^_" },
    ],
    "no-duplicate-imports": "error",

    // 2. Type-System Escape Hatches
    "@typescript-eslint/no-explicit-any": "error",
    "@typescript-eslint/ban-ts-comment": [
      "error",
      {
        "ts-ignore": true,
        "ts-nocheck": true,
        "ts-expect-error": "allow-with-description",
      },
    ],

    // 3. Swallowed Errors & Debug Leftovers
    "no-empty": ["error", { allowEmptyCatch: false }],
    "no-useless-catch": "error",
    "no-console": ["error", { allow: ["warn", "error"] }],
    "no-alert": "error",

    // 4. Complexity Inflation & Arrow Anti-Pattern
    "max-depth": ["error", 3],
    "max-lines-per-function": [
      "warn",
      { max: 55, skipBlankLines: true, skipComments: true },
    ],
    "no-lonely-if": "error",
    "no-else-return": "error",
  },
};
