import { ocrFile, formatFor } from "@/lib/clova";

const MAX = 10 * 1024 * 1024;

export async function POST(req: Request) {
  const form = await req.formData().catch(() => null);
  const file = form?.get("file");
  if (!(file instanceof File)) return Response.json({ error: "file required" }, { status: 400 });
  if (file.size > MAX) return Response.json({ error: "file too large (max 10MB)" }, { status: 400 });
  if (!formatFor(file.type)) return Response.json({ error: "unsupported file type" }, { status: 400 });
  try {
    const text = await ocrFile({ name: file.name, mime: file.type, bytes: new Uint8Array(await file.arrayBuffer()) });
    return Response.json({ text });
  } catch (e) {
    return Response.json({ error: (e as Error).message }, { status: 502 });
  }
}
