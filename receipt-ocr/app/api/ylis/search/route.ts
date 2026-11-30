import { getYlisAdapter } from "@/lib/ylis";

const DATE = /^\d{4}-\d{2}-\d{2}$/;

export async function POST(req: Request) {
  const b = await req.json().catch(() => null);
  if (!b || typeof b.shipper !== "string" || !b.shipper || !DATE.test(b.dateFrom) || !DATE.test(b.dateTo)) {
    return Response.json({ error: "shipper, dateFrom, dateTo(YYYY-MM-DD) required" }, { status: 400 });
  }
  try {
    const orders = await getYlisAdapter().search({ shipper: b.shipper, dateFrom: b.dateFrom, dateTo: b.dateTo });
    return Response.json({ orders });
  } catch (e) {
    return Response.json({ error: (e as Error).message }, { status: 501 });
  }
}
