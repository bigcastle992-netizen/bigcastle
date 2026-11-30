import { parseStatement, type Statement } from "./parse-statement";
import { searchWindow } from "./date-window";
import { matchOrders, type YlisOrder } from "./match";

export type YlisSearchFn = (q: { shipper: string; dateFrom: string; dateTo: string }) => Promise<YlisOrder[]>;

export type RowResult = {
  fileName: string;
  statement: Statement;
  match: { status: "auto" | "ambiguous" | "none" | "failed"; candidates: YlisOrder[] };
};

export async function processText(
  fileName: string,
  ocrText: string,
  deps: { search: YlisSearchFn; shipper: string; before?: number; after?: number },
): Promise<RowResult> {
  return processStatement(fileName, parseStatement(ocrText), deps);
}

export async function processStatement(
  fileName: string,
  statement: Statement,
  deps: { search: YlisSearchFn; shipper: string; before?: number; after?: number },
): Promise<RowResult> {
  if (!statement.voucherValid || !statement.voucherNo || !statement.deliveryDate) {
    return { fileName, statement, match: { status: "failed", candidates: [] } };
  }
  const w = searchWindow(statement.deliveryDate, deps.before, deps.after);
  const orders = await deps.search({ shipper: deps.shipper, dateFrom: w.from, dateTo: w.to });
  return { fileName, statement, match: matchOrders(statement.voucherNo, orders) };
}

export async function processFile(
  file: File,
  deps: { ocr: (f: File) => Promise<string>; search: YlisSearchFn; shipper: string; before?: number; after?: number },
): Promise<RowResult> {
  let text = "";
  try {
    text = await deps.ocr(file);
  } catch {
    text = "";
  }
  return processText(file.name, text, deps);
}
