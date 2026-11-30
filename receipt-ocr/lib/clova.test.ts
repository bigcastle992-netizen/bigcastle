import { it, expect, vi, beforeEach } from "vitest";
import { ocrFile } from "./clova";

beforeEach(() => {
  process.env.CLOVA_OCR_URL = "https://example.test/ocr";
  process.env.CLOVA_OCR_SECRET = "s3cret";
});

const okResponse = (body: unknown) => new Response(JSON.stringify(body), { status: 200 });
const page = (words: [string, boolean][]) => ({ inferResult: "SUCCESS", fields: words.map(([t, lb]) => ({ inferText: t, lineBreak: lb })) });

it("sends secret, pdf format and joins pages", async () => {
  const f = vi.fn(async () => okResponse({ images: [page([["증빙번호:", false], ["202610210101", true]]), page([["총계", false], ["594,000", true]])] }));
  const text = await ocrFile({ name: "a.pdf", mime: "application/pdf", bytes: new Uint8Array([1, 2]) }, f as unknown as typeof fetch);
  expect(text).toBe("증빙번호: 202610210101\n총계 594,000\n");
  const [url, init] = f.mock.calls[0] as unknown as [string, RequestInit];
  expect(url).toBe("https://example.test/ocr");
  expect((init.headers as Record<string, string>)["X-OCR-SECRET"]).toBe("s3cret");
  expect(JSON.parse(init.body as string).images[0].format).toBe("pdf");
});
it("jpg format", async () => {
  const f = vi.fn(async () => okResponse({ images: [] }));
  await ocrFile({ name: "a.jpg", mime: "image/jpeg", bytes: new Uint8Array([1]) }, f as unknown as typeof fetch);
  expect(JSON.parse(((f.mock.calls[0] as unknown) as [string, RequestInit])[1].body as string).images[0].format).toBe("jpg");
});
it("throws on http error", async () => {
  const f = vi.fn(async () => new Response("no", { status: 500 }));
  await expect(ocrFile({ name: "a.png", mime: "image/png", bytes: new Uint8Array([1]) }, f as unknown as typeof fetch)).rejects.toThrow(/500/);
});
it("throws when not configured", async () => {
  delete process.env.CLOVA_OCR_URL;
  await expect(ocrFile({ name: "a.png", mime: "image/png", bytes: new Uint8Array([1]) }, vi.fn() as unknown as typeof fetch)).rejects.toThrow(/CLOVA_OCR_URL/);
});
