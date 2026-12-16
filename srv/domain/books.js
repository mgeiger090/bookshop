/**
 * Domain rules for books (pure, no cds/DB access).
 * Validation functions return an i18n message key from app/_i18n/messages*.properties, or null if valid.
 * Books are passed as flat records with foreign keys (e.g. `genre_ID`, `status_code`).
 */

/** Fields required for submission (FR-003), in model order: reported element name → record key. */
const REQUIRED_FIELDS = {
  isbn: 'isbn', title: 'title', authors: 'authors', publisher: 'publisher_ID', genre: 'genre_ID',
  language: 'language_code', releaseDate: 'releaseDate', pages: 'pages', format: 'format_code',
  price: 'price', currency: 'currency_code', blurb: 'blurb',
}

/** Fields sales may still change on published books (FR-015). */
const PUBLISHED_EDITABLE = new Set(['price', 'currency_code', 'stock'])

/** Keys of a (draft) payload that never count as a business change. */
const TECHNICAL_FIELDS = new Set([
  'ID', 'IsActiveEntity', 'HasActiveEntity', 'HasDraftEntity', 'DraftAdministrativeData_DraftUUID',
  'createdAt', 'createdBy', 'modifiedAt', 'modifiedBy', 'lowStock', 'isRejected',
])

const isBlank = value => value == null || (typeof value === 'string' && value.trim() === '')

const books = {

  /** ISBN as digits only; hyphens and spaces are ignored on input (FR-002). */
  normalizeIsbn(isbn) {
    if (isBlank(isbn)) return null
    return String(isbn).replace(/[\s-]/g, '')
  },

  /** Checks length and check digit of an ISBN-13; a missing ISBN is valid here. */
  validateIsbn(isbn) {
    const digits = books.normalizeIsbn(isbn)
    if (digits == null) return null
    if (!/^\d{13}$/.test(digits)) return 'ISBN_LENGTH'
    const sum = [...digits.slice(0, 12)].reduce((total, digit, i) => total + Number(digit) * (i % 2 ? 3 : 1), 0)
    return (10 - (sum % 10)) % 10 === Number(digits[12]) ? null : 'ISBN_CHECK_DIGIT'
  },

  /** Names of the fields still missing for submission; `pages` must be > 0 except for e-books. */
  missingFields(book) {
    return Object.entries(REQUIRED_FIELDS).filter(([field, key]) => {
      switch (field) {
        case 'authors': return !book.authors?.length
        case 'pages': return book.format_code !== 'EB' && !(book.pages > 0)
        default: return isBlank(book[key])
      }
    }).map(([field]) => field)
  },

  /** Whoever submitted or last edited a book must not approve it (FR-013). */
  violatesFourEyes(book, user) {
    const id = typeof user === 'string' ? user : user?.id
    return !!id && (book.submittedBy === id || book.lastEditedBy === id)
  },

  /**
   * Checks `changes` (e.g. an update or draft-activation payload) against the current `book`.
   * Only scalar values that differ from `book` count as changes, as draft activation sends the full record.
   */
  lockedFieldChanges(book, changes) {
    const changed = Object.keys(changes).filter(key =>
      !TECHNICAL_FIELDS.has(key) &&
      (changes[key] === null || typeof changes[key] !== 'object') &&
      changes[key] !== book[key]
    )
    if (!changed.length) return null
    switch (book.status_code) {
      case 'D': return null
      case 'P': return changed.every(key => PUBLISHED_EDITABLE.has(key)) ? null : 'PUBLISHED_FIELDS_LOCKED'
      case 'X': return 'ARCHIVED_IMMUTABLE'
      default: return 'DRAFTS_ONLY'
    }
  },
}

module.exports = books
