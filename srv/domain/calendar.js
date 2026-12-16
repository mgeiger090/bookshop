/**
 * Calendar rules of the publishing house (pure, no cds/DB access).
 * Dates are ISO strings 'YYYY-MM-DD' as delivered by CAP for `Date` elements.
 */
const calendar = {

  /** The calendar date of `now` in the given time zone, e.g. '2027-03-01'. */
  today(now = new Date(), timeZone = 'Europe/Berlin') {
    return new Intl.DateTimeFormat('en-CA', { timeZone, year: 'numeric', month: '2-digit', day: '2-digit' })
      .format(now)
  },

  /** A book is due for publication from 00:00 (Europe/Berlin) on its release date. */
  isDue(releaseDate, now = new Date()) {
    return !!releaseDate && releaseDate <= calendar.today(now)
  },
}

module.exports = calendar
