const cds = require('@sap/cds')
const lifecycle = require('./lifecycle')

const PUBLICATION_INTERVAL = 5 * 60 * 1000

// Tests call lifecycle.publishDueBooks(now) directly to stay deterministic (Constitution III).
if (!cds.env.profiles.includes('test')) {
  cds.once('served', () => {
    cds.spawn({ every: PUBLICATION_INTERVAL, user: cds.User.privileged }, tx => lifecycle.publishDueBooks(new Date(), tx))
  })
}

module.exports = cds.server
