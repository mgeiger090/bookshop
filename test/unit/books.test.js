const books = require('../../srv/domain/books')

describe('@EDIT-002 books.normalizeIsbn', () => {
  test('ignores hyphens and spaces (FR-002)', () => {
    expect(books.normalizeIsbn('978-3-16 148410-0')).toBe('9783161484100')
  })
})

describe('@EDIT-002 books.validateIsbn', () => {
  test('accepts a valid ISBN-13', () => {
    expect(books.validateIsbn('978-3-16-148410-0')).toBeNull()
  })

  test('rejects an invalid check digit', () => {
    expect(books.validateIsbn('978-3-16-148410-1')).toBe('ISBN_CHECK_DIGIT')
  })

  test('rejects values without 13 digits', () => {
    expect(books.validateIsbn('12345')).toBe('ISBN_LENGTH')
    expect(books.validateIsbn('97831614841000')).toBe('ISBN_LENGTH')
  })
})

describe('@EDIT-001 books.validateIsbn', () => {
  test('accepts drafts without ISBN (completeness is checked on submit)', () => {
    expect(books.validateIsbn(null)).toBeNull()
    expect(books.validateIsbn('')).toBeNull()
  })
})

describe('@EDIT-007 @EDIT-008 books.missingFields', () => {
  const complete = {
    isbn: '9783161484100', title: 'Nachtfrost', authors: [{ author_ID: 'a1' }],
    publisher_ID: 'p1', genre_ID: 'g1', language_code: 'de', releaseDate: '2027-03-01',
    pages: 320, format_code: 'HC', price: 18, currency_code: 'EUR', blurb: 'Kalt.'
  }

  test('returns nothing for a complete draft', () => {
    expect(books.missingFields(complete)).toEqual([])
  })

  test('names a missing blurb', () => {
    expect(books.missingFields({ ...complete, blurb: null })).toEqual(['blurb'])
  })

  test('treats blank strings and empty author lists as missing', () => {
    expect(books.missingFields({ ...complete, title: '  ', authors: [] })).toEqual(['title', 'authors'])
  })

  test('requires pages > 0 except for e-books (FR-003)', () => {
    expect(books.missingFields({ ...complete, pages: 0 })).toEqual(['pages'])
    expect(books.missingFields({ ...complete, pages: 0, format_code: 'EB' })).toEqual([])
  })
})

describe('@REVIEW-006 @REVIEW-007 @REVIEW-008 books.violatesFourEyes', () => {
  const book = { submittedBy: 'alice', lastEditedBy: 'david' }

  test('is violated by the submitter', () => {
    expect(books.violatesFourEyes(book, 'alice')).toBe(true)
  })

  test('is violated by the last editor', () => {
    expect(books.violatesFourEyes(book, { id: 'david' })).toBe(true)
  })

  test('is not violated by another reviewer', () => {
    expect(books.violatesFourEyes(book, 'clara')).toBe(false)
  })
})

describe('books.lockedFieldChanges', () => {
  const published = { status_code: 'P', title: 'Nachtfrost', isbn: '9783161484100', price: '18.00', stock: 10 }

  test('@SALES-001 allows price changes of published books within a full draft payload', () => {
    const payload = { ...published, price: 16, ID: 'b1', IsActiveEntity: true, modifiedAt: 'now', authors: [] }
    expect(books.lockedFieldChanges(published, payload)).toBeNull()
  })

  test('@SALES-003 allows stock changes of published books', () => {
    expect(books.lockedFieldChanges(published, { stock: 25 })).toBeNull()
  })

  test('@LIFE-004 locks bibliographic data of published books', () => {
    expect(books.lockedFieldChanges(published, { title: 'Neu' })).toBe('PUBLISHED_FIELDS_LOCKED')
    expect(books.lockedFieldChanges(published, { isbn: '9780000000002' })).toBe('PUBLISHED_FIELDS_LOCKED')
    expect(books.lockedFieldChanges(published, { releaseDate: '2030-01-01' })).toBe('PUBLISHED_FIELDS_LOCKED')
  })

  test('@LIFE-008 rejects any change to archived books', () => {
    expect(books.lockedFieldChanges({ ...published, status_code: 'X' }, { price: 16 })).toBe('ARCHIVED_IMMUTABLE')
  })

  test('@EDIT-012 locks books in review', () => {
    expect(books.lockedFieldChanges({ status_code: 'R', title: 'A' }, { title: 'B' })).toBe('DRAFTS_ONLY')
  })

  test('@EDIT-001 allows changes to drafts', () => {
    expect(books.lockedFieldChanges({ status_code: 'D', title: 'A' }, { title: 'B' })).toBeNull()
  })
})
