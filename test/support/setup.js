/**
 * Test bootstrap for step definitions: in-memory CAP server, DB reset per scenario, clock and error helpers.
 *
 * Usage in test/steps/<feature>.steps.js (top level, before defineFeature):
 *   const { test, expectRejected } = require('../support/setup').bootstrap()
 */
const path = require('node:path')
const cds = require('@sap/cds')
const { setJestCucumberConfiguration } = require('jest-cucumber')
const calendar = require('../../srv/domain/calendar')

// Tracks bind only the scenarios of their scope, so a step file may cover a subset of a feature file.
setJestCucumberConfiguration({ scenariosMustMatchFeatureFile: false })

const PROJECT = path.resolve(__dirname, '../..')

/** Deterministic points in time for time-dependent scenarios (FR-014). */
const clock = {

  /** The instant at which `time` ('HH:MM') of `date` ('YYYY-MM-DD') is reached in Europe/Berlin. */
  berlin(date, time = '00:00') {
    for (const offset of ['+01:00', '+02:00']) {
      const instant = new Date(`${date}T${time}:00${offset}`)
      const hhmm = new Intl.DateTimeFormat('de-DE', { timeZone: 'Europe/Berlin', hour: '2-digit', minute: '2-digit' }).format(instant)
      if (calendar.today(instant) === date && hhmm === time) return instant
    }
    throw new Error(`Invalid Berlin time ${date} ${time}`)
  },
}

/** All messages of a failed request: the top-level message and those of its details. */
const messagesOf = error => {
  const body = error?.response?.data?.error
  return body ? [body.message, ...(body.details ?? []).map(detail => detail.message)] : []
}

/** Awaits a request that must fail and checks that one of its messages equals `message`; returns the error. */
async function expectRejected(promise, message) {
  let error
  try { await promise } catch (e) { error = e }
  if (!error) throw new Error(`Expected a rejection with "${message}", but the request succeeded`)
  expect(messagesOf(error)).toContain(message)
  return error
}

/** Starts the server once per step file and resets the in-memory DB before every scenario (Constitution III). */
function bootstrap() {
  const test = cds.test(PROJECT)
  beforeEach(() => test.data.reset())
  return { test, cds, clock, expectRejected }
}

module.exports = { bootstrap, clock, expectRejected, messagesOf }
