export type Mapping = { fileName: string; voucherNo: string; orderNo: string; confirmedAt: string };

const DB = "receipt-ocr";
const STORE = "mappings";

function open(): Promise<IDBDatabase> {
  return new Promise((resolve, reject) => {
    const r = indexedDB.open(DB, 1);
    r.onupgradeneeded = () => r.result.createObjectStore(STORE, { keyPath: "voucherNo" });
    r.onsuccess = () => resolve(r.result);
    r.onerror = () => reject(r.error);
  });
}

export async function saveMapping(m: Mapping): Promise<void> {
  const db = await open();
  await new Promise<void>((res, rej) => {
    const t = db.transaction(STORE, "readwrite");
    t.objectStore(STORE).put(m);
    t.oncomplete = () => res();
    t.onerror = () => rej(t.error);
  });
}

export async function listMappings(): Promise<Mapping[]> {
  const db = await open();
  return new Promise((res, rej) => {
    const q = db.transaction(STORE).objectStore(STORE).getAll();
    q.onsuccess = () => res((q.result as Mapping[]).sort((a, b) => b.confirmedAt.localeCompare(a.confirmedAt)));
    q.onerror = () => rej(q.error);
  });
}
