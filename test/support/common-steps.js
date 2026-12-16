/**
 * Reusable jest-cucumber steps for recurring phrases across feature files (Constitution II).
 * jest-cucumber binds steps per scenario and in order, so each function registers exactly one step:
 *
 *   const steps = require('../support/common-steps')
 *   test('…', ({ given, when, then }) => {
 *     const world = steps.world()
 *     steps.userHasRole(given)
 *     steps.bookHasStatus(given, world)
 *     when(/^"(\w+)" das Buch "(.+)" freigibt$/, (user, title) => world.attempt(…))
 *     steps.isRejectedWith(then, world)
 *   })
 */
const users = require('./users')
const fixtures = require('./fixtures')
const { messagesOf } = require('./setup')

const steps = {

  /** Per-scenario state shared by the steps: current book title and outcome of the last `When`. */
  world() {
    return {
      title: undefined,
      response: undefined,
      error: undefined,
      /** Runs a request of a `When` step and records its response or error instead of throwing. */
      async attempt(request) {
        this.response = this.error = undefined
        try { this.response = await request } catch (e) { this.error = e }
        return this.response
      },
    }
  },

  /** `"clara" hat die Rolle "Lektor"` and `"david" hat die Rollen "Redakteur" und "Lektor"` */
  userHasRole(step) {
    step(/^"(\w+)" hat die Rollen? "([^"]+)"(?: und "([^"]+)")?$/, (user, ...roles) => {
      for (const role of roles.filter(Boolean)) expect(users.hasRole(user, role)).toBe(true)
    })
  },

  /**
   * `das Buch "X" hat den Status "S"` incl. the variants
   * `das Buch "X" im Genre "G" hat den Status "S"`, `ein Buch im Genre "G" hat den Status "S"`,
   * `… mit einem Erscheinungsdatum in der Vergangenheit|Zukunft` and `… mit dem Erscheinungsdatum "2027-03-01"`.
   */
  bookHasStatus(step, world) {
    step(
      /^(?:das Buch "([^"]+)"|ein Buch)(?: im Genre "([^"]+)")? hat den Status "([^"]+)"(?: mit (?:einem Erscheinungsdatum in der (Vergangenheit|Zukunft)|dem Erscheinungsdatum "([^"]+)"))?$/,
      async (title = 'Testbuch', genre, status, relative, releaseDate) => {
        world.title = title
        await fixtures.givenBook(title, {
          status,
          ...(genre && { genre }),
          ...(relative && { releaseDate: relative === 'Vergangenheit' ? fixtures.PAST_DATE : fixtures.FUTURE_DATE }),
          ...(releaseDate && { releaseDate }),
        })
      }
    )
  },

  /** `hat das Buch den Status "S"` and `das Buch hat weiterhin den Status "S"` – checks the current book in the DB. */
  bookStatusIs(step, world) {
    step(/^(?:hat das Buch|das Buch hat weiterhin) den Status "([^"]+)"$/, async status => {
      const book = await fixtures.bookByTitle(world.title)
      expect(book?.status_code).toBe(fixtures.STATUS[status])
    })
  },

  /** `wird die Freigabe mit dem Hinweis "…" abgelehnt` (any action noun) */
  isRejectedWith(step, world) {
    step(/^wird (?:das|die|der) .+ mit dem Hinweis "(.+)" abgelehnt$/, message => steps.expectError(world, message))
  },

  /** `erhält "karl" den Hinweis "Buch nicht gefunden"` */
  userGetsMessage(step, world) {
    step(/^erhält "(\w+)" den Hinweis "(.+)"$/, (_user, message) => steps.expectError(world, message))
  },

  /** Asserts that the last `When` failed with `message` (top-level message or one of its details). */
  expectError(world, message) {
    if (!world.error) throw new Error(`Expected a rejection with "${message}", but the request succeeded`)
    expect(messagesOf(world.error)).toContain(message)
  },
}

module.exports = steps
