#!/usr/bin/env node
/* eslint-disable no-console -- CLI report output */
/**
 * Behaviour coverage (Constitution III, research.md R-15):
 * maps every Gherkin scenario in test/features to its jest-cucumber result in test/reports/jest.json,
 * writes test/reports/behaviour.json (tag → status) and exits ≠ 0 unless every scenario passed and none is @wip.
 *
 * Usage: node test/behaviour-coverage.js [featuresDir] [jestJson] [reportJson]
 */
const fs = require('node:fs')
const path = require('node:path')
const { AstBuilder, GherkinClassicTokenMatcher, Parser } = require('@cucumber/gherkin')
const { IdGenerator } = require('@cucumber/messages')

const [
  featuresDir = path.join(__dirname, 'features'),
  jestJson = path.join(__dirname, 'reports/jest.json'),
  reportJson = path.join(__dirname, 'reports/behaviour.json'),
] = process.argv.slice(2)

const SCENARIO_TAG = /^@[A-Z]+-\d+$/
const WIP = '@wip'

const escapeRegExp = text => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')

/** Scenarios of a feature file with their stable tag; outline titles may contain <placeholders>. */
function scenariosOf(file) {
  const parser = new Parser(new AstBuilder(IdGenerator.uuid()), new GherkinClassicTokenMatcher())
  const { feature } = parser.parse(fs.readFileSync(file, 'utf8'))
  if (!feature) return []
  const featureTags = feature.tags.map(t => t.name)
  const children = feature.children.flatMap(child => child.rule ? child.rule.children : [child])
  return children.filter(child => child.scenario).map(({ scenario }) => {
    const tags = [...featureTags, ...scenario.tags.map(t => t.name)]
    return {
      tag: tags.find(t => SCENARIO_TAG.test(t)),
      feature: feature.name,
      title: scenario.name,
      file: path.relative(process.cwd(), file),
      wip: tags.includes(WIP),
    }
  })
}

/** Jest test results of a scenario: same feature (describe) and same title, placeholders matching any value. */
function resultsOf(scenario, assertions) {
  const title = new RegExp('^' + escapeRegExp(scenario.title).replace(/<[^>]+>/g, '.*') + '$', 'i')
  return assertions.filter(a => a.ancestorTitles.includes(scenario.feature) && title.test(a.title))
}

function statusOf(scenario, results) {
  if (scenario.wip) return 'wip'
  if (!results.length || results.every(r => r.status === 'pending' || r.status === 'skipped')) return 'missing'
  if (results.some(r => r.status === 'failed')) return 'failed'
  return results.every(r => r.status === 'passed') ? 'passed' : 'missing'
}

function main() {
  const features = fs.readdirSync(featuresDir).filter(f => f.endsWith('.feature')).sort()
  const scenarios = features.flatMap(f => scenariosOf(path.join(featuresDir, f)))
  const jest = fs.existsSync(jestJson) ? JSON.parse(fs.readFileSync(jestJson, 'utf8')) : { testResults: [] }
  const assertions = jest.testResults.flatMap(r => r.assertionResults)

  const report = { summary: {}, scenarios: {} }
  for (const scenario of scenarios) {
    const key = scenario.tag ?? `${scenario.file}: ${scenario.title}`
    report.scenarios[key] = {
      status: statusOf(scenario, resultsOf(scenario, assertions)),
      feature: scenario.feature,
      title: scenario.title,
      file: scenario.file,
    }
  }
  const entries = Object.values(report.scenarios)
  const count = status => entries.filter(e => e.status === status).length
  report.summary = {
    total: entries.length,
    passed: count('passed'),
    failed: count('failed'),
    missing: count('missing'),
    wip: count('wip'),
    untagged: scenarios.filter(s => !s.tag).length,
    coverage: entries.length ? Math.round((count('passed') / entries.length) * 1000) / 10 : 100,
  }

  fs.mkdirSync(path.dirname(reportJson), { recursive: true })
  fs.writeFileSync(reportJson, JSON.stringify(report, null, 2) + '\n')

  const { total, passed, failed, missing, wip, untagged, coverage } = report.summary
  console.log(`Behaviour coverage: ${coverage} % (${passed}/${total} passed, ${failed} failed, ${missing} missing, ${wip} @wip)`)
  for (const [tag, e] of Object.entries(report.scenarios)) if (e.status !== 'passed') console.log(`  ${e.status.padEnd(7)} ${tag}  ${e.title}`)
  const ok = passed === total && untagged === 0
  if (!ok) process.exitCode = 1
}

main()
