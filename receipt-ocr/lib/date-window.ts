function shift(date: string, days: number): string {
  const [y, m, d] = date.split("-").map(Number);
  const t = new Date(Date.UTC(y, m - 1, d + days));
  return t.toISOString().slice(0, 10);
}

export function searchWindow(deliveryDate: string, before = 7, after = 3): { from: string; to: string } {
  return { from: shift(deliveryDate, -before), to: shift(deliveryDate, after) };
}
