/**
 * Shared lifecycle steps of books: status history and automatic publication.
 * Runs within the current transaction (cds.context) unless a transaction is passed.
 */
const cds = require('@sap/cds')
const calendar = require('./domain/calendar')

const SYSTEM = 'System'
let lastChangedAt = 0

/** Strictly increasing timestamps keep the history in order, even for transitions within the same millisecond. */
const nextChangedAt = () => {
  lastChangedAt = Math.max(Date.now(), lastChangedAt + 1)
  return new Date(lastChangedAt).toISOString()
}

const lifecycle = {

  SYSTEM,

  /** Writes exactly one history entry for a status transition; `user` is a user ID, a cds.User or 'System'. */
  async recordTransition(tx, bookID, from, to, user, comment = null) {
    const { StatusChanges } = cds.entities('bookshop')
    await (tx ?? cds).run(INSERT.into(StatusChanges).entries({
      book_ID: bookID,
      fromStatus_code: from,
      toStatus_code: to,
      changedAt: nextChangedAt(),
      changedBy: (typeof user === 'string' ? user : user?.id) ?? SYSTEM,
      comment,
    }))
  },

  /** Publishes all approved books whose release date is reached in Europe/Berlin; returns their IDs. */
  async publishDueBooks(now = new Date(), tx = cds) {
    const { Books } = cds.entities('bookshop')
    const due = await tx.run(SELECT.from(Books).columns('ID')
      .where({ status_code: 'A', releaseDate: { '<=': calendar.today(now) } }))
    const published = []
    for (const { ID } of due) {
      const updated = await tx.run(UPDATE(Books).set({ status_code: 'P' }).where({ ID, status_code: 'A' }))
      if (!updated) continue
      await lifecycle.recordTransition(tx, ID, 'A', 'P', SYSTEM)
      published.push(ID)
    }
    return published
  },
}

module.exports = lifecycle
