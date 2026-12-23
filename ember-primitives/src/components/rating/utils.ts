export function isString(x: unknown) {
  return typeof x === 'string';
}

export function lte(a: number, b: number) {
  return a <= b;
}

/**
 * Handles exponent notation too, since `String(1e-7)` is `"1e-7"`.
 */
export function decimalPlaces(x: number) {
  const [mantissa = '', exponent = '0'] = String(x).split('e');
  const fraction = mantissa.split('.')[1]?.length ?? 0;

  return Math.max(0, fraction - Number(exponent));
}
