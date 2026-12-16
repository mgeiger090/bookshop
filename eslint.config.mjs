import cds from '@sap/cds/eslint.config.mjs'
import cdsPlugin from '@sap/eslint-plugin-cds'

export default [
  { ignores: ['gen/', 'mta_archives/', 'resources/', 'coverage/', 'test/reports/', '**/dist/', '**/*.min.js'] },
  ...cds.recommended,
  { files: ['**/*.js'], languageOptions: { sourceType: 'commonjs' } },
  cdsPlugin.configs.recommended,
  cdsPlugin.configs.js.recommended,
]
