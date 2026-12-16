const calendar = require('../../srv/domain/calendar')

// FR-014: publication from 00:00 German time (Europe/Berlin), incl. summer time
describe('@LIFE-002 calendar.today', () => {
  test('returns the Berlin date from midnight Berlin time (winter, UTC+1)', () => {
    expect(calendar.today(new Date('2027-02-28T23:00:00Z'))).toBe('2027-03-01')
    expect(calendar.today(new Date('2027-02-28T22:59:00Z'))).toBe('2027-02-28')
  })

  test('respects summer time (UTC+2)', () => {
    expect(calendar.today(new Date('2027-07-14T22:00:00Z'))).toBe('2027-07-15')
    expect(calendar.today(new Date('2027-07-14T21:59:00Z'))).toBe('2027-07-14')
  })
})

describe('calendar.isDue', () => {
  test('@LIFE-002 is due on the release date from 00:00 Berlin time', () => {
    expect(calendar.isDue('2027-03-01', new Date('2027-02-28T23:00:00Z'))).toBe(true)
  })

  test('@LIFE-001 is not due before the release date', () => {
    expect(calendar.isDue('2027-03-01', new Date('2027-02-28T22:59:00Z'))).toBe(false)
  })

  test('@LIFE-003 is due for release dates in the past', () => {
    expect(calendar.isDue('2020-01-01', new Date('2027-02-28T23:00:00Z'))).toBe(true)
  })
})
