/**
 * Mock users of the demo (contracts/authorization.md) and HTTP clients acting on their behalf.
 */
const cds = require('@sap/cds')

/** German role names used in the feature files → CAP roles. */
const ROLES = {
  Kunde: 'Customer',
  Redakteur: 'Editor',
  Lektor: 'Reviewer',
  Vertrieb: 'Sales',
  Administrator: 'Admin',
}

const users = {

  ROLES,

  /** CAP roles configured for a mock user, e.g. ['Editor', 'Reviewer'] for david. */
  rolesOf(user) {
    const roles = cds.env.requires.auth.users?.[user]?.roles ?? []
    // cds mocked auth turns the configured role arrays into role maps ({ Editor: 1 }) at server start
    return Array.isArray(roles) ? roles : Object.keys(roles)
  },

  /** True if the mock user has the role given by its German name. */
  hasRole(user, role) {
    return users.rolesOf(user).includes(ROLES[role] ?? role)
  },

  /** HTTP client of `test` (cds.test) authenticated via Basic-Auth as `user`; without a user it is anonymous. */
  clientOf(test, user) {
    const options = (config = {}) => ({
      ...config,
      ...(user && { auth: { username: user, password: '' } }),
      headers: { 'Accept-Language': 'de', ...config.headers },
    })
    return {
      get: (url, config) => test.get(url, options(config)),
      delete: (url, config) => test.delete(url, options(config)),
      post: (url, data, config) => test.post(url, data, options(config)),
      patch: (url, data, config) => test.patch(url, data, options(config)),
      put: (url, data, config) => test.put(url, data, options(config)),
    }
  },
}

module.exports = users
