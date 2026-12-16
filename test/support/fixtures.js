/**
 * DB-level fixtures for `Given` steps: set up state directly in the database, never via services of other tracks.
 * All fixtures upsert by their natural name (book title, author name), so demo data and fixtures never collide.
 */
const cds = require('@sap/cds')

/** German status names used in the feature files → BookStatuses codes. */
const STATUS = {
  'Entwurf': 'D',
  'In Prüfung': 'R',
  'Freigegeben': 'A',
  'Veröffentlicht': 'P',
  'Archiviert': 'X',
}

const FUTURE_DATE = '2099-01-01'
const PAST_DATE = '2020-01-01'
const TEST_PUBLISHER = 'Testverlag'
const TEST_AUTHOR = 'Testautor'

// ISBN prefix 979-1 is reserved for tests; demo data uses 978.
let isbnCounter = 0
const nextTestIsbn = () => {
  const body = '9791' + String(++isbnCounter).padStart(8, '0')
  const sum = [...body].reduce((total, digit, i) => total + Number(digit) * (i % 2 ? 3 : 1), 0)
  return body + ((10 - (sum % 10)) % 10)
}

const entities = () => cds.entities('bookshop')

const statusCode = status => STATUS[status] ?? status

/** Upserts by `where`; returns the stored record. */
async function upsert(entity, where, data) {
  const existing = await SELECT.one.from(entity).where(where)
  if (existing) {
    await UPDATE(entity).set(data).where({ ID: existing.ID })
    return SELECT.one.from(entity).where({ ID: existing.ID })
  }
  const ID = data.ID ?? cds.utils.uuid()
  await INSERT.into(entity).entries({ ID, ...where, ...data })
  return SELECT.one.from(entity).where({ ID })
}

const fixtures = {

  STATUS,
  FUTURE_DATE,
  PAST_DATE,

  /** ID of a genre given by full path ('Belletristik > Krimi') or by name ('Belletristik'). */
  async genreID(genre) {
    const { Genres } = entities()
    const found = await SELECT.one.from(Genres).columns('ID').where({ fullName: genre })
      ?? await SELECT.one.from(Genres).columns('ID').where({ name: genre })
    if (!found) throw new Error(`Unknown genre "${genre}"`)
    return found.ID
  },

  /** Current DB state of a book, incl. its authors (ordered) and history (chronological). */
  async bookByTitle(title) {
    const { Books } = entities()
    return SELECT.one.from(Books, b => {
      b`*`, b.authors(a => { a`*`, a.author(x => x.name) }), b.history(h => h`*`)
    }).where({ title })
  },

  async givenPublisher(name = TEST_PUBLISHER) {
    return upsert(entities().Publishers, { name }, {})
  },

  async givenAuthor(name = TEST_AUTHOR, { dateOfBirth = '1970-01-01', nationality = 'DE', ...rest } = {}) {
    return upsert(entities().Authors, { name }, { dateOfBirth, nationality_code: nationality, ...rest })
  },

  /**
   * Upserts a book by title. Defaults to a complete, valid book (all submission fields set) with a future
   * release date, so that `approve` does not publish it immediately. Pass `null` to leave a field empty.
   * @param {string} title
   * @param {object} [options] status (German name or code), genre (name or path), authors (names, in order),
   *   publisher (name), releaseDate, stock, price, submittedBy, lastEditedBy, …further Books elements
   */
  async givenBook(title, {
    status = 'D', genre = 'Belletristik', authors = [TEST_AUTHOR], publisher = TEST_PUBLISHER,
    releaseDate = FUTURE_DATE, language = 'de', format = 'HC', currency = 'EUR', ...rest
  } = {}) {
    const { Books, BookAuthors } = entities()
    const existing = await SELECT.one.from(Books).columns('ID', 'isbn').where({ title })
    const book = await upsert(Books, { title }, {
      isbn: existing?.isbn ?? nextTestIsbn(),
      genre_ID: genre && await fixtures.genreID(genre),
      publisher_ID: publisher && (await fixtures.givenPublisher(publisher)).ID,
      language_code: language,
      format_code: format,
      currency_code: currency,
      releaseDate,
      pages: 300,
      price: 18,
      stock: 10,
      blurb: `Klappentext zu ${title}`,
      status_code: statusCode(status),
      ...rest,
    })
    await DELETE.from(BookAuthors).where({ book_ID: book.ID })
    for (const [i, name] of (authors ?? []).entries()) {
      const author = await fixtures.givenAuthor(name)
      await INSERT.into(BookAuthors).entries({ book_ID: book.ID, author_ID: author.ID, position: i + 1 })
    }
    return book
  },

  /** Inserts an order of `quantity` copies of the book `title`; price and currency default to the book's. */
  async givenOrder(title, { quantity = 1, customer = 'karl', orderedAt = new Date().toISOString(), ...rest } = {}) {
    const { Books, Orders } = entities()
    const book = await SELECT.one.from(Books).where({ title })
    if (!book) throw new Error(`Unknown book "${title}"`)
    const ID = cds.utils.uuid()
    await INSERT.into(Orders).entries({
      ID, book_ID: book.ID, quantity, customer, orderedAt, price: book.price, currency_code: book.currency_code, ...rest,
    })
    return SELECT.one.from(Orders).where({ ID })
  },

  /** Replaces all genre assignments of an editor by the given genres (names or paths). */
  async givenEditorGenres(user, genres) {
    const { EditorGenres } = entities()
    await DELETE.from(EditorGenres).where({ user })
    for (const genre of genres)
      await INSERT.into(EditorGenres).entries({ ID: cds.utils.uuid(), user, genre_ID: await fixtures.genreID(genre) })
  },
}

module.exports = fixtures
