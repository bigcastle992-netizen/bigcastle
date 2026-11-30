export type OcrInput = { name: string; mime: string; bytes: Uint8Array };

const FORMATS: Record<string, string> = {
  "application/pdf": "pdf",
  "image/jpeg": "jpg",
  "image/png": "png",
};

export function formatFor(mime: string): string | null {
  return FORMATS[mime] ?? null;
}

type Field = { inferText: string; lineBreak?: boolean };

export async function ocrFile(file: OcrInput, fetchFn: typeof fetch = fetch): Promise<string> {
  const url = process.env.CLOVA_OCR_URL;
  const secret = process.env.CLOVA_OCR_SECRET;
  if (!url) throw new Error("CLOVA_OCR_URL is not set");
  if (!secret) throw new Error("CLOVA_OCR_SECRET is not set");
  const format = formatFor(file.mime);
  if (!format) throw new Error(`unsupported file type: ${file.mime}`);

  const res = await fetchFn(url, {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-OCR-SECRET": secret },
    body: JSON.stringify({
      version: "V2",
      requestId: crypto.randomUUID(),
      timestamp: Date.now(),
      images: [{ format, name: file.name, data: Buffer.from(file.bytes).toString("base64") }],
    }),
  });
  if (!res.ok) throw new Error(`CLOVA OCR failed: HTTP ${res.status}`);

  const json = (await res.json()) as { images?: { fields?: Field[] }[] };
  let out = "";
  for (const img of json.images ?? []) {
    let line = "";
    for (const f of img.fields ?? []) {
      line += (line ? " " : "") + f.inferText;
      if (f.lineBreak) {
        out += line + "\n";
        line = "";
      }
    }
    if (line) out += line + "\n";
  }
  return out;
}
