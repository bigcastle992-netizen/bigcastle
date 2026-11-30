# 인수증 OCR → YLIS 매핑 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 거래명세서/인수증 PDF·이미지를 OCR로 읽어 증빙번호를 뽑고, YLIS 주문번호(증빙번호 포함)와 매핑·확정하는 웹사이트.

**Architecture:** Next.js(App Router, TypeScript) 단일 앱. 순수 로직(`lib/`)은 파서·중복제거·매처로 분리해 vitest로 검증하고, 서버 라우트가 CLOVA OCR과 `YlisAdapter`를 호출한다. 화면은 업로드→결과표→확정 흐름이며 이력은 브라우저 저장.

**Tech Stack:** Next.js, TypeScript, vitest, 브라우저 IndexedDB(네이티브 API), CLOVA OCR(HTTP).

**Spec:** `docs/superpowers/specs/2026-11-30-receipt-ocr-ylis-design.md`

## Global Constraints
- 증빙번호: 12자리 숫자, 앞 8자리는 납품일자(YYYYMMDD)와 일치해야 유효.
- YLIS 조회: 화주 + 접수일자 필수. 기본 구간 = 납품일 -7일 ~ +3일. 화주 기본값 `한국팜비오`.
- 주문번호가 증빙번호를 **포함**(substring)하면 후보.
- 후보 1건 = 자동 제안, 0건/2건 이상 = 수동. 저장은 항상 사용자 확정 후.
- 같은 증빙번호(보관용 2쪽)는 1건으로 합친다.
- YLIS 계정/비밀번호를 서버에 저장하지 않는다. OCR 키는 서버 환경변수(`CLOVA_OCR_URL`, `CLOVA_OCR_SECRET`)에만 둔다.
- 1차에서 수령 서명 인식은 제외.

## Review Focus
- OCR이 숫자 사이에 공백을 넣음(`2026 1021 0101`) → 공백 제거 후 인식.
- 증빙번호를 한 자리 오독(날짜 접두사 불일치) → 유효하지 않음으로 표시하고 수동 입력 가능.
- 후보 2건 이상(같은 증빙번호를 포함하는 주문번호 여럿) → 자동 확정 금지.
- 명세서가 아닌 파일/빈 OCR 결과 → 오류 없이 "인식 실패" 행으로 표시.
- 조회 구간 경계(납품일 -7, +3일 당일 포함) 및 월말/연말 넘어가는 날짜 계산.

---

### Task 1: 프로젝트 골격 + 명세서 파서
**Files:**
- Create: `package.json`, `tsconfig.json`, `next.config.mjs`, `vitest.config.ts`, `.gitignore`, `.env.example`
- Create: `lib/parse-statement.ts`
- Test: `lib/parse-statement.test.ts`

**Interfaces:**
- Produces: `type Statement = { voucherNo: string | null; deliveryDate: string | null /* YYYY-MM-DD */; buyerBizNo: string | null; buyerName: string | null; total: number | null; voucherValid: boolean }`
- Produces: `parseStatement(ocrText: string): Statement`

- [ ] **Step 1:** `next`, `react`, `react-dom`, `typescript`, `vitest` 설치(npm), `npm test` 스크립트를 `vitest run`으로 설정.
- [ ] **Step 2: 실패 테스트 작성** (`parse-statement.test.ts`)
  - `"납품년월일 : 2026년10월21일 증 빙 번 호: 202610210101 ... 총 계 594,000"` → `voucherNo==="202610210101"`, `deliveryDate==="2026-10-21"`, `total===594000`, `voucherValid===true`
  - 두 번째 샘플 `202608030348`, `2026년08월03일`, `3,755,560` 동일 방식
  - 공백 삽입 `"증빙번호: 2026 1021 0101"` → `"202610210101"`
  - 접두사 불일치(`"2026년10월21일"` + `"202610220101"`) → `voucherValid===false`
  - 빈 문자열 → 모든 필드 null, `voucherValid===false`
- [ ] **Step 3:** `npx vitest run lib/parse-statement.test.ts` → FAIL 확인.
- [ ] **Step 4:** `parseStatement` 구현. 정규식 기반: 라벨(`증\s*빙\s*번\s*호`) 뒤 숫자(공백 허용)에서 12자리 추출, 날짜는 `\d{4}\s*년\s*\d{1,2}\s*월\s*\d{1,2}\s*일`, 사업자번호 `\d{3}-\d{2}-\d{5}` 중 첫 번째가 공급받는자, 합계는 `총\s*계` 뒤 숫자.
- [ ] **Step 5:** 테스트 PASS 확인 후 커밋 `feat: statement parser`.

### Task 2: 중복 제거 + 조회 구간 + 매처
**Files:**
- Create: `lib/dedupe.ts`, `lib/date-window.ts`, `lib/match.ts`
- Test: `lib/dedupe.test.ts`, `lib/date-window.test.ts`, `lib/match.test.ts`

**Interfaces:**
- Consumes: `Statement` (Task 1)
- Produces: `type YlisOrder = { orderNo: string; shipperName: string; receivedDate: string /* YYYY-MM-DD */; consigneeName: string }`
- Produces: `dedupeByVoucher(items: Statement[]): Statement[]` (voucherNo 같으면 1건, voucherNo null은 모두 유지)
- Produces: `searchWindow(deliveryDate: string, before = 7, after = 3): { from: string; to: string }`
- Produces: `matchOrders(voucherNo: string, orders: YlisOrder[]): { status: "auto" | "ambiguous" | "none"; candidates: YlisOrder[] }`

- [ ] **Step 1: 실패 테스트**
  - dedupe: 증빙번호 같은 2개 → 1개; null 2개 → 2개
  - window: `searchWindow("2026-10-21")` → `{from:"2026-10-14", to:"2026-10-24"}`; `searchWindow("2026-01-02")` → `from:"2025-12-26"`; `searchWindow("2026-12-30")` → `to:"2027-01-02"`
  - match: 주문번호 `"ORD-202610210101-01"`가 포함 → `auto`; 포함 2건 → `ambiguous`; 0건 → `none`; 부분 일치(`20261021010`)는 후보 아님
- [ ] **Step 2:** 실행해 FAIL 확인.
- [ ] **Step 3:** 구현(날짜 계산은 UTC 기준 `Date`로 일 단위 가산, 로컬 타임존 영향 없게).
- [ ] **Step 4:** PASS 확인, 커밋 `feat: dedupe, search window, matcher`.

### Task 3: YLIS 어댑터(모의) + API 라우트
**Files:**
- Create: `lib/ylis/adapter.ts`, `lib/ylis/mock.ts`, `lib/ylis/index.ts`
- Create: `app/api/ylis/search/route.ts`
- Test: `lib/ylis/mock.test.ts`

**Interfaces:**
- Consumes: `YlisOrder` (Task 2)
- Produces: `interface YlisAdapter { search(q: { shipper: string; dateFrom: string; dateTo: string }): Promise<YlisOrder[]> }`
- Produces: `getYlisAdapter(): YlisAdapter` (환경변수 `YLIS_MODE=mock`이 기본; 그 외 값은 "미구현" 오류)
- Produces: `POST /api/ylis/search` body `{shipper, dateFrom, dateTo}` → `{orders: YlisOrder[]}`

- [ ] **Step 1: 실패 테스트** — mock이 샘플 두 건(`...202610210101...`, `...202608030348...`)을 `receivedDate`와 shipper로 필터해 반환. 구간 밖이면 빈 배열.
- [ ] **Step 2–4:** 구현·검증. 라우트는 입력 검증(날짜 형식, shipper 필수) 실패 시 400.
- [ ] **Step 5:** 커밋 `feat: ylis adapter (mock) and search route`.

### Task 4: CLOVA OCR 클라이언트 + 라우트
**Files:**
- Create: `lib/clova.ts`, `app/api/ocr/route.ts`
- Test: `lib/clova.test.ts`

**Interfaces:**
- Produces: `ocrFile(file: { name: string; mime: string; bytes: Uint8Array }, fetchFn = fetch): Promise<string>` — 모든 페이지의 `fields[].inferText`를 줄바꿈(`lineBreak` 존중)으로 이어 한 문자열로 반환.
- Produces: `POST /api/ocr` (multipart `file`) → `{ text: string }`; 파일 10MB 초과/미지원 형식은 400.

- [ ] **Step 1: 실패 테스트** — fetch를 가짜로 주입. 요청 헤더에 `X-OCR-SECRET`, 본문 `images[0].format`이 pdf→`"pdf"`, jpg→`"jpg"`; 다중 페이지 응답이 하나의 텍스트로 합쳐짐; 비정상 응답(500)은 예외.
- [ ] **Step 2–4:** 구현·검증(`CLOVA_OCR_URL`, `CLOVA_OCR_SECRET` 미설정 시 명확한 오류).
- [ ] **Step 5:** 커밋 `feat: clova ocr client and route`.

### Task 5: 화면(업로드→결과→확정) + 이력
**Files:**
- Create: `app/page.tsx`, `app/layout.tsx`, `app/globals.css`
- Create: `lib/history.ts` (IndexedDB 래퍼), `lib/pipeline.ts`
- Test: `lib/pipeline.test.ts`

**Interfaces:**
- Consumes: 모든 이전 태스크의 함수/API
- Produces: `processFile(file: File, deps: { ocr: (f: File) => Promise<string>; search: YlisSearchFn; shipper: string }): Promise<RowResult>` where `RowResult = { fileName; statement: Statement; match: { status: "auto"|"ambiguous"|"none"|"failed"; candidates: YlisOrder[] } }`
- Produces: `saveMapping(row: { fileName; voucherNo; orderNo; confirmedAt: string }): Promise<void>`, `listMappings(): Promise<…[]>`

- [ ] **Step 1: 실패 테스트(pipeline)** — OCR 텍스트가 정상이면 `auto`; 증빙번호 유효하지 않으면 YLIS를 호출하지 않고 `failed`; OCR 빈 문자열은 `failed`; 후보 2건은 `ambiguous`.
- [ ] **Step 2–4:** `processFile` 구현 후 UI: 다중 업로드, 행별 상태 배지(자동/확인필요/없음/실패), 후보 선택 드롭다운, 증빙번호 수동 수정, **확정** 버튼(누를 때만 `saveMapping`), 화주·조회구간 설정 입력, 이력 탭. 한국어 UI.
- [ ] **Step 5:** 커밋 `feat: upload, review and confirm UI with history`.

### Task 6: 문서 + 수동 점검
**Files:**
- Create: `README.md`(앱 폴더 안), `.env.example` 갱신

- [ ] **Step 1:** README에 로컬 실행, 환경변수, Vercel 배포, YLIS 실제 연동 시 어댑터 교체 방법을 기록.
- [ ] **Step 2:** `npm run build` 성공과 `npm test` 전체 PASS 확인.
- [ ] **Step 3:** 샘플 PDF 2개로 수동 점검(OCR 키가 없으면 파서·화면만 확인하고 그 사실을 보고).
- [ ] **Step 4:** 커밋 `docs: readme and env example`.
