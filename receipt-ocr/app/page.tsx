"use client";
import { useEffect, useState, type DragEvent } from "react";
import { processFile, processStatement, type RowResult, type YlisSearchFn } from "@/lib/pipeline";
import { saveMapping, listMappings, type Mapping } from "@/lib/history";

type Row = RowResult & { id: number; chosen: string; confirmed: boolean };

const STATUS: Record<RowResult["match"]["status"], string> = {
  auto: "자동 매핑",
  ambiguous: "확인 필요",
  none: "주문 없음",
  failed: "인식 실패",
};

const search: YlisSearchFn = async (q) => {
  const r = await fetch("/api/ylis/search", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(q) });
  const j = await r.json();
  if (!r.ok) throw new Error(j.error ?? "YLIS 조회 실패");
  return j.orders;
};

const ocr = async (f: File): Promise<string> => {
  const fd = new FormData();
  fd.append("file", f);
  const r = await fetch("/api/ocr", { method: "POST", body: fd });
  const j = await r.json();
  if (!r.ok) throw new Error(j.error ?? "OCR 실패");
  return j.text;
};

let nextId = 1;

export default function Page() {
  const [tab, setTab] = useState<"work" | "history">("work");
  const [shipper, setShipper] = useState("한국팜비오");
  const [before, setBefore] = useState(7);
  const [after, setAfter] = useState(3);
  const [rows, setRows] = useState<Row[]>([]);
  const [busy, setBusy] = useState(false);
  const [over, setOver] = useState(false);
  const [error, setError] = useState("");
  const [history, setHistory] = useState<Mapping[]>([]);

  useEffect(() => {
    if (tab === "history") listMappings().then(setHistory).catch(() => setHistory([]));
  }, [tab]);

  const toRow = (r: RowResult): Row => ({
    ...r, id: nextId++, confirmed: false,
    chosen: r.match.status === "auto" ? r.match.candidates[0].orderNo : "",
  });

  async function add(files: FileList | File[]) {
    setBusy(true);
    setError("");
    try {
      const added: Row[] = [];
      for (const f of Array.from(files)) {
        let r: RowResult;
        try {
          r = await processFile(f, { ocr, search, shipper, before, after });
        } catch (e) {
          setError(`${f.name}: ${(e as Error).message}`);
          continue;
        }
        const v = r.statement.voucherNo;
        const seen = v && [...rows, ...added].some((x) => x.statement.voucherNo === v);
        if (!seen) added.push(toRow(r));
      }
      setRows((p) => [...p, ...added]);
    } finally {
      setBusy(false);
    }
  }

  async function rematch(id: number, voucherNo: string) {
    const row = rows.find((r) => r.id === id);
    if (!row) return;
    const statement = {
      ...row.statement,
      voucherNo,
      voucherValid: /^\d{12}$/.test(voucherNo) && !!row.statement.deliveryDate && voucherNo.slice(0, 8) === row.statement.deliveryDate.replace(/-/g, ""),
    };
    try {
      const r = await processStatement(row.fileName, statement, { search, shipper, before, after });
      setRows((p) => p.map((x) => (x.id === id ? { ...toRow(r), id } : x)));
    } catch (e) {
      setError((e as Error).message);
    }
  }

  async function confirm(row: Row) {
    if (!row.chosen || !row.statement.voucherNo) return;
    await saveMapping({ fileName: row.fileName, voucherNo: row.statement.voucherNo, orderNo: row.chosen, confirmedAt: new Date().toISOString() });
    setRows((p) => p.map((x) => (x.id === row.id ? { ...x, confirmed: true } : x)));
  }

  const onDrop = (e: DragEvent) => {
    e.preventDefault();
    setOver(false);
    if (e.dataTransfer.files.length) add(e.dataTransfer.files);
  };

  return (
    <main>
      <h1>인수증 OCR · YLIS 주문 매핑</h1>
      <div className="tabs">
        <button className={tab === "work" ? "" : "ghost"} onClick={() => setTab("work")}>작업</button>
        <button className={tab === "history" ? "" : "ghost"} onClick={() => setTab("history")}>이력</button>
      </div>

      {tab === "work" && (
        <>
          <div className="card row">
            <label>화주<input value={shipper} onChange={(e) => setShipper(e.target.value)} /></label>
            <label>조회 시작(납품일 −일)<input type="number" min={0} value={before} onChange={(e) => setBefore(Number(e.target.value))} /></label>
            <label>조회 종료(납품일 +일)<input type="number" min={0} value={after} onChange={(e) => setAfter(Number(e.target.value))} /></label>
          </div>

          <div className={`card drop${over ? " over" : ""}`} onDragOver={(e) => { e.preventDefault(); setOver(true); }} onDragLeave={() => setOver(false)} onDrop={onDrop}>
            <p>PDF 또는 이미지(JPG/PNG)를 끌어다 놓거나 선택하세요 (파일당 10MB 이하)</p>
            <input type="file" multiple accept="application/pdf,image/jpeg,image/png" disabled={busy} onChange={(e) => e.target.files && add(e.target.files)} />
            {busy && <p className="mut">읽는 중…</p>}
          </div>
          {error && <p className="failed">{error}</p>}

          {rows.length > 0 && (
            <div className="card" style={{ overflowX: "auto" }}>
              <table>
                <thead><tr><th>파일</th><th>증빙번호</th><th>납품일</th><th>합계</th><th>상태</th><th>YLIS 주문번호</th><th /></tr></thead>
                <tbody>
                  {rows.map((r) => (
                    <tr key={r.id}>
                      <td>{r.fileName}</td>
                      <td>
                        <input defaultValue={r.statement.voucherNo ?? ""} size={14} onBlur={(e) => e.target.value !== (r.statement.voucherNo ?? "") && rematch(r.id, e.target.value.replace(/\s/g, ""))} />
                      </td>
                      <td>{r.statement.deliveryDate ?? "-"}</td>
                      <td>{r.statement.total?.toLocaleString() ?? "-"}</td>
                      <td><span className={`badge ${r.match.status}`}>{r.confirmed ? "확정됨" : STATUS[r.match.status]}</span></td>
                      <td>
                        {r.match.candidates.length > 0 ? (
                          <select value={r.chosen} disabled={r.confirmed} onChange={(e) => setRows((p) => p.map((x) => (x.id === r.id ? { ...x, chosen: e.target.value } : x)))}>
                            <option value="">선택…</option>
                            {r.match.candidates.map((c) => <option key={c.orderNo} value={c.orderNo}>{c.orderNo} ({c.consigneeName})</option>)}
                          </select>
                        ) : <span className="mut">-</span>}
                      </td>
                      <td><button disabled={!r.chosen || r.confirmed} onClick={() => confirm(r)}>확정</button></td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>
          )}
        </>
      )}

      {tab === "history" && (
        <div className="card" style={{ overflowX: "auto" }}>
          {history.length === 0 ? <p className="mut">확정된 매핑이 없습니다.</p> : (
            <table>
              <thead><tr><th>확정 시각</th><th>파일</th><th>증빙번호</th><th>YLIS 주문번호</th></tr></thead>
              <tbody>{history.map((h) => <tr key={h.voucherNo}><td>{new Date(h.confirmedAt).toLocaleString("ko-KR")}</td><td>{h.fileName}</td><td>{h.voucherNo}</td><td>{h.orderNo}</td></tr>)}</tbody>
            </table>
          )}
        </div>
      )}
    </main>
  );
}
