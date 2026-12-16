/**
 * Domain rules for orders (pure, no cds/DB access).
 * Validation functions return an i18n message key, or null if valid.
 */
const orders = {

  /** At least one whole copy must be ordered. */
  validateQuantity(quantity) {
    return Number.isInteger(quantity) && quantity >= 1 ? null : 'QUANTITY_TOO_LOW'
  },
}

module.exports = orders
