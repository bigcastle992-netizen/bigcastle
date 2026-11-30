# Blogger 백업 · 구조 요약

백업일: 2026-11-30 · 블로그: 정보냥이의 맛집과 여행 노트 · 총 13건(발행 12 + 초안 1), 고정 페이지 1건(백업 대상 아님).
파일: `index.json`(목록), `<id>.html`(본문 원문), `blog-info.json`(블로그 메타). 모든 작업은 읽기(GET)만 수행.

## 1. 공개 주소 / 라벨 / 이미지 호스트
- 공개 주소: https://infonyangi.blogspot.com/
- 라벨(글 수): 여행 12, 맛집 11, 해외여행 7, 나는솔로 3, 국내여행 3, 일본 2, 그 외 1건씩: 상하이, 중국, 후쿠오카, 다낭, 베트남, 호이안, 교토, 도쿠시마, 오사카, 제주도, 발리, 대만, 타이베이, 속초, 양양, 여수, 도쿄, 방송촬영지
- 이미지 호스트(src/href 빈도): `lh3.googleusercontent.com` 254 (직접 촬영 사진, `=w1000`), `upload.wikimedia.org` 32 (Wikimedia 사진). 링크 전용: `commons.wikimedia.org` 33, `creativecommons.org` 31(저작자 표기), `tong.visitkorea.or.kr` 11 / `www.kogl.or.kr` 11 (한국관광공사 공공누리), `www.youtube.com` 2 (iframe 임베드).

## 2. 본문 반복 구조
글 시작은 `<p>` 도입 한 단락 → 목차 → 한눈에 보기 → 요약 → 안내 팁 → 본문 순서.

| 요소 | 마크업 | 비고 |
|---|---|---|
| 목차 상자 | `<!--bc-toc--><details class="bc-toc" style=...>…</details><!--/bc-toc-->` | 13/13 글. `<summary>`「📍 목차 · 장소 바로가기」, `<ol>`: Day 링크(굵게) + `<br>` 아래 장소 링크(이모지 포함). 앵커 `#bc-sN` |
| Day 소제목 | `<h2 id="bc-sN">Day 1 (5/4 토) · 제목</h2>` | h2 79개. 마지막은 「다녀와서 정리한 팁」「마무리」 |
| 장소 소제목 | `<h3 id="bc-sN">🍜 장소명 · 지역</h3>` | 이모지 접두. h3 260개(장소 + bc-info 내부 제목 포함) |
| 장소 정보 | `<div class="bc-info"><h3>이름</h3><table><tbody><tr><th>위치</th><td>주소</td></tr><tr><th>참고</th>…` | 141개. 표는 모두 이 상자 안(속성 없는 `<table>`), th=항목명 td=값 |
| 여행 한눈에 보기 | `bc-info` 첫 번째(기간·지역·숙소·이동) | 표 형태 동일 |
| 요약 상자 | `<div class="bc-summary"><b>먹은 곳 요약</b><ul><li><b>날짜</b> 장소 · 장소</li>` | 13개 |
| 팁/안내 | `<div class="bc-tip">…</div>` | 49개 (주소·영업시간 확인 안내 등) |
| 사진 | `<figure class="bc-photo"><img alt loading="lazy" src=…/></figure>` | 297개. 외부(위키) 사진은 `<figcaption>`에 작가·CC 라이선스 링크 (45개) |
| 영상 | `<div class="bc-video">` + 반응형 `<iframe>` (YouTube) | 2개(발리 글) |
| 인용 | `<blockquote>`, `<small>` | 13개씩 |

`bc-*` 클래스(bc-toc, bc-info, bc-summary, bc-tip, bc-photo, bc-video)의 CSS는 글 본문에 없음 → 테마(템플릿) CSS에 있는 것으로 보임. 테마는 API로 읽지 못해 확인 불가(아래 3번). 개편 시 이 클래스명을 유지하거나 CSS를 함께 옮겨야 함.

### 인라인 스타일(주로 목차 상자)
- 색: `#b5543a`(포인트, 92회), `#6b4e3d`(본문 갈색, 119회), `#fff8ef`(상자 배경), `#ecd9c3`(테두리 `1px solid`), `#8A7B70`(2회), `#000`
- 모양: `border-radius:12px`, 상자 `margin:1.2em 0;padding:.7em 1em`, 목차 `line-height:1.9`, 장소 링크 `font-size:.92em`
- `font-family` 지정은 없음(글꼴은 테마를 따름).

## 3. 테마(템플릿) API 확인
읽기(GET)만 시도, 쓰기 시도 없음.
- `GET /blogger/v3/blogs/{id}/template`, `/theme`, `/templates` → 모두 **404**. 해당 엔드포인트 없음.
- Blogger API v3의 리소스는 Blogs, Posts, Pages, Comments, Users, PageViews, PostUserInfos, BlogUserInfos뿐이며 템플릿/테마를 읽거나 쓰는 메서드가 없다고 판단됨(공식 문서 미확인, 위 404 결과 기준).
- 결론: 테마 XML/CSS는 API로 백업·수정 불가. 블로그 관리 화면 > 테마 > 백업(다운로드)에서 수동으로 받아야 함.
