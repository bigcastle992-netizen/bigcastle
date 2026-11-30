# 인수증 OCR · YLIS 주문 매핑

거래명세서/인수증(PDF·JPG·PNG)을 CLOVA OCR로 읽어 **증빙번호**를 뽑고, YLIS 주문번호(증빙번호를 포함)와 매핑·확정합니다.

## 실행
```bash
cp .env.example .env.local   # CLOVA_OCR_URL, CLOVA_OCR_SECRET 입력
npm install
npm run dev                  # http://localhost:3000
npm test                     # 단위 테스트
```

## 환경변수
- `CLOVA_OCR_URL`, `CLOVA_OCR_SECRET`: CLOVA OCR 호출 주소와 시크릿(서버에서만 사용)
- `YLIS_MODE`: 기본 `mock`(샘플 2건). 실제 연동 전까지는 모의 데이터로 동작

## 배포
Vercel 등 서버리스에 그대로 배포 가능합니다(개인 서버 불필요). 위 환경변수를 호스팅 설정에 등록하세요.

## YLIS 실제 연동 붙이기
`lib/ylis/adapter.ts`의 `YlisAdapter.search({shipper, dateFrom, dateTo})`를 구현하는 클래스를 만들고 `lib/ylis/index.ts`의 `getYlisAdapter()`에서 `YLIS_MODE`로 선택하게 하면 됩니다. YLIS 계정·비밀번호를 서버에 저장하는 방식은 쓰지 않습니다. 호출 주소는 YLIS 배송현황조회 화면의 개발자도구(Network) 캡처 또는 용마로지스 공식 문서로 확인합니다.

## 동작 규칙
- 증빙번호는 12자리이고 앞 8자리가 납품일자와 같아야 유효합니다.
- YLIS 조회 구간은 납품일 −7일 ~ +3일(화면에서 변경 가능), 화주는 기본 `한국팜비오`.
- 주문번호가 증빙번호를 포함하면 후보이며, 후보 1건이면 자동 제안, 0건·2건 이상이면 직접 선택합니다. 저장은 항상 **확정** 버튼을 눌렀을 때만 됩니다.
- 이력은 브라우저(IndexedDB)에 저장됩니다.
