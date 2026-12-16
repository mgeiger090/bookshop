/**
 * Domain rules for the genre hierarchy (pure, no cds/DB access).
 */
const SEPARATOR = ' > '

const genres = {

  /** Full path name, e.g. 'Belletristik > Krimi > Skandinavien'. */
  fullNameOf(parent, name) {
    return parent ? parent.fullName + SEPARATOR + name : name
  },

  /** Closure rows for a new genre: itself plus all ancestor IDs of its parent. */
  ancestorRows(genreID, parentAncestors = []) {
    return [genreID, ...parentAncestors].map(ancestor_ID => ({ genre_ID: genreID, ancestor_ID }))
  },
}

module.exports = genres
