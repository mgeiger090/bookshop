const genres = require('../../srv/domain/genres')

describe('@ADMIN-001 genres.fullNameOf', () => {
  test('uses the name for root genres', () => {
    expect(genres.fullNameOf(null, 'Belletristik')).toBe('Belletristik')
  })

  test('prefixes the full name of the parent', () => {
    expect(genres.fullNameOf({ fullName: 'Belletristik > Krimi' }, 'Skandinavien'))
      .toBe('Belletristik > Krimi > Skandinavien')
  })
})

describe('@ADMIN-001 genres.ancestorRows', () => {
  test('a sub-genre is its own ancestor and inherits all ancestors of its parent', () => {
    expect(genres.ancestorRows('g3', ['g2', 'g1'])).toEqual([
      { genre_ID: 'g3', ancestor_ID: 'g3' },
      { genre_ID: 'g3', ancestor_ID: 'g2' },
      { genre_ID: 'g3', ancestor_ID: 'g1' }
    ])
  })
})
