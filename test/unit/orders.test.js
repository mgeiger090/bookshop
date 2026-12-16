const orders = require('../../srv/domain/orders')

describe('@SHOP-008 orders.validateQuantity', () => {
  test('accepts one or more copies', () => {
    expect(orders.validateQuantity(1)).toBeNull()
    expect(orders.validateQuantity(3)).toBeNull()
  })

  test('rejects zero copies', () => {
    expect(orders.validateQuantity(0)).toBe('QUANTITY_TOO_LOW')
  })
})
