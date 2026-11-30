import re,os
D="/tmp/claude-0/-home-user-bigcastle/028e2f27-e52a-59b7-bd2e-a957c6145b83/scratchpad/design"
P=[ # key,title,kind,place,country,date,dur,count,kw
("shanghai","상하이 4박 5일 맛집 여행","여행","상하이","중국","2026.03.24","4박 5일",12,"딤섬 · 훠궈 · 와이탄 야경 · 디즈니랜드"),
("fukuoka","후쿠오카 2박 3일 맛집 여행","여행","후쿠오카","일본","2025.10.27","2박 3일",10,"스시 · 모츠나베 · 야키니쿠 · 츠케멘"),
("danang","다낭 2박 3일 맛집 여행","여행","다낭","베트남","2025.06.02","2박 3일",8,"티엔킴 · 오행산 · 호이안 소원배"),
("japan","도쿠시마·교토·오사카 5박 6일","여행","도쿠시마","일본","2025.05.06","5박 6일",17,"도쿠시마 라멘 · 규카츠 · 미와 소면"),
("jeju","제주 2박 3일 맛집 여행","여행","제주","한국","2025.01.06","2박 3일",9,"고등어회 · 돌우럭 · 동백 포레스트"),
("bali","발리 8일 맛집·여행 후기","여행","발리","인도네시아","2024.10.11","8일",14,"우붓 와룽 · 짱구 비치클럽"),
("taiwan","대만 4박 5일 맛집 여행","여행","타이베이","대만","2024.05.25","4박 5일",15,"딘타이펑 · 예류 · 지우펀"),
("yangyang","양양·속초 2박 3일 맛집 여행","여행","양양","한국","2024.05.06","2박 3일",7,"막국수 · 대게 · 속초아이"),
("yeosu","여수 2박 3일 맛집 여행","여행","여수","한국","2023.12.18","2박 3일",5,"굴구이 · 간장게장 · 아쿠아플라넷"),
("tokyo","도쿄 3박 4일 맛집 여행","여행","도쿄","일본","2023.04.09","3박 4일",12,"신주쿠 · 아사쿠사 · 가와구치코"),
]
def fonts(*fs):
    return "".join(f'<link rel="stylesheet" href="node_modules/@fontsource/{f}">' for f in fs)
body=open("/home/user/bigcastle/blog-theme/posts/fukuoka-2025.html").read()
i=[m.start() for m in re.finditer(r"<h2",body)]
post_body=body[:i[1]] if len(i)>1 else body
post_body=re.sub(r'src="(https://lh3[^"]+)"',lambda m:'src="'+m.group(1)+'"',post_body)
# 상세용: 사진은 원격 이미지가 로드 안 될 수 있어 로컬 표지로 대체
post_body=re.sub(r'<img alt="([^"]*)" loading="lazy" src="https://lh3[^"]+" />',lambda m:f'<img alt="{m.group(1)}" src="img/fukuoka.jpg" />',post_body)
def doc(title,css,fontlinks,inner,w=1200):
    return f'<!doctype html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>{title}</title>{fontlinks}<style>{css}</style></head><body>{inner}</body></html>'
BASE="*{box-sizing:border-box}img{max-width:100%;display:block}a{color:inherit;text-decoration:none}body{margin:0}"
# ---------------- A. 냥이의 여권 ----------------
A_CSS=BASE+"""
:root{--navy:#1F3A5F;--stamp:#D9452B;--paper:#F6F1E7;--ink:#22262B;--sky:#D5E6F0;--line:#d8cfbd}
body{background:var(--paper);color:var(--ink);font-family:'Noto Sans KR',sans-serif;line-height:1.7}
.top{background:var(--navy);color:#fff}.top .in{max-width:1180px;margin:auto;padding:14px 24px;display:flex;align-items:center;gap:14px}
.top .logo{font-family:'Black Han Sans';font-size:26px;letter-spacing:-.01em}.top img{width:44px;height:44px;border-radius:50%;object-fit:cover;border:2px solid #fff}
.top nav{margin-left:auto;display:flex;gap:22px;font-size:15px;opacity:.95}
.wrap{max-width:1180px;margin:0 auto;padding:28px 24px;display:grid;grid-template-columns:1fr 290px;gap:36px}
.ticket{display:grid;grid-template-columns:1.15fr 1fr;background:#fff;border-radius:18px;overflow:hidden;box-shadow:0 10px 30px -14px rgba(31,58,95,.45);position:relative}
.ticket .ph{min-height:360px;background-size:cover;background-position:center}
.ticket .info{padding:28px 30px 26px;border-left:2px dashed var(--line);position:relative}
.ticket .info:before,.ticket .info:after{content:"";position:absolute;left:-14px;width:26px;height:26px;border-radius:50%;background:var(--paper)}
.ticket .info:before{top:-13px}.ticket .info:after{bottom:-13px}
.route{display:flex;align-items:center;gap:12px;font-family:'Black Han Sans';font-size:34px;color:var(--navy);line-height:1.1}
.route small{display:block;font:500 12px 'Noto Sans KR';color:#6b7380;margin-bottom:2px}
.route i{flex:1;border-top:2px dotted var(--navy);position:relative;height:0;min-width:30px}
.route i:after{content:"✈";position:absolute;right:-2px;top:-13px;font-size:20px;font-style:normal;background:#fff;padding-left:4px}
.ticket h2{font-size:21px;margin:22px 0 8px;line-height:1.4;letter-spacing:-.02em}
.ticket p{margin:0;color:#4b525c;font-size:14.5px}
.meta{display:flex;gap:26px;margin-top:20px;font-size:13px;color:#6b7380}.meta b{display:block;font-size:17px;color:var(--ink)}
.go{display:inline-block;margin-top:22px;background:var(--stamp);color:#fff;padding:10px 20px;border-radius:999px;font-weight:700;font-size:14px}
.sec{font-family:'Black Han Sans';font-size:22px;margin:38px 0 14px;color:var(--navy);display:flex;align-items:baseline;gap:12px}.sec small{font:400 13px 'Noto Sans KR';color:#6b7380}
.stamps{display:flex;flex-wrap:wrap;gap:12px}
.st{width:108px;height:108px;border:3px solid var(--stamp);border-radius:50%;color:var(--stamp);display:grid;place-content:center;text-align:center;font-family:'Black Han Sans';font-size:19px;line-height:1.15;transform:rotate(var(--r));position:relative;opacity:.92}
.st:before{content:"";position:absolute;inset:5px;border:1px solid var(--stamp);border-radius:50%}.st small{font:700 11px 'Noto Sans KR';display:block}
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:18px}
.tk{background:#fff;border-radius:14px;overflow:hidden;box-shadow:0 6px 18px -12px rgba(31,58,95,.5)}
.tk .ph{aspect-ratio:4/3;background-size:cover;background-position:center}
.tk .bd{padding:12px 14px 12px;border-top:2px dashed var(--line)}.tk h3{font-size:15px;margin:0 0 6px;line-height:1.4}
.tk .row{display:flex;justify-content:space-between;font-size:12.5px;color:#6b7380}.tk .row b{color:var(--navy)}
aside .box{background:#fff;border-radius:16px;padding:20px;margin-bottom:18px;box-shadow:0 6px 18px -12px rgba(31,58,95,.5)}
aside .me{text-align:center}aside .me img{width:112px;height:112px;border-radius:50%;margin:0 auto 10px;border:3px solid var(--sky)}
aside h4{font-family:'Noto Sans KR';font-weight:700;font-size:16px;margin:0 0 10px;color:var(--navy)}
.chips{display:flex;flex-wrap:wrap;gap:8px}.chips span{background:var(--sky);color:var(--navy);padding:5px 12px;border-radius:999px;font-size:13px;font-weight:500}
@media(max-width:820px){.wrap{grid-template-columns:1fr;padding:16px}.ticket{grid-template-columns:1fr}.ticket .ph{min-height:220px}.ticket .info{border-left:0;border-top:2px dashed var(--line)}.ticket .info:before{top:-13px;left:-13px}.ticket .info:after{top:-13px;right:-13px;left:auto;bottom:auto}.grid{grid-template-columns:1fr 1fr;gap:12px}.top nav{display:none}.route{font-size:28px}.st{width:92px;height:92px;font-size:16px}}
"""
def a_home():
    h=P[0]
    stamps="".join(f'<div class="st" style="--r:{r}deg"><span>{c}<small>{n}회</small></span></div>' for c,n,r in [("일본",3,-6),("한국",3,4),("중국",1,-3),("대만",1,7),("베트남",1,-5),("인도네시아",1,3)])
    tix="".join(f'<a class="tk"><div class="ph" style="background-image:url(img/{p[0]}.jpg)"></div><div class="bd"><h3>{p[1]}</h3><div class="row"><span>{p[4]} · <b>{p[6]}</b></span><span>{p[5][:7]}</span></div></div></a>' for p in P[1:])
    return f"""<div class="top"><div class="in"><img src="img/avatar.jpg"><span class="logo">정보냥이</span><nav><a>홈</a><a>여행</a><a>맛집</a><a>소개</a></nav></div></div>
<div class="wrap"><main>
<a class="ticket"><div class="ph" style="background-image:url(img/{h[0]}.jpg)"></div><div class="info">
<div class="route"><span><small>출발</small>서울</span><i></i><span><small>도착</small>{h[3]}</span></div>
<h2>{h[1]}: 점도덕·라오지스·난샹 샤오룽바오부터 와이탄 야경까지</h2><p>딤섬과 본토 가정식, 훠궈, 예원의 불빛과 디즈니랜드까지 장소별로 정리했어요.</p>
<div class="meta"><span>일정<b>{h[6]}</b></span><span>들른 곳<b>{h[7]}곳</b></span><span>날짜<b>{h[5][:7]}</b></span></div><span class="go">이 여행 읽기</span></div></a>
<div class="sec">여권 도장 <small>다녀온 나라</small></div><div class="stamps">{stamps}</div>
<div class="sec">지난 여행 <small>최신순</small></div><div class="grid">{tix}</div></main>
<aside><div class="box me"><img src="img/avatar.jpg"><h4>정보냥이</h4><p style="margin:0;font-size:14px;color:#4b525c">맛집과 여행을 다녀와서 정리해요.</p></div>
<div class="box"><h4>나라별로 보기</h4><div class="chips"><span>일본 3</span><span>한국 3</span><span>중국 1</span><span>대만 1</span><span>베트남 1</span><span>인도네시아 1</span></div></div>
<div class="box"><h4>맛집 · 여행</h4><div class="chips"><span>맛집</span><span>여행</span><span>해외여행</span><span>국내여행</span></div></div></aside></div>"""
A_POST=A_CSS+"""
.pwrap{max-width:760px;margin:0 auto;padding:30px 22px}
.phead{border-bottom:2px dashed var(--line);padding-bottom:18px;margin-bottom:8px}.phead .m{font-size:13px;color:var(--stamp);font-weight:700}.phead h1{font-family:'Black Han Sans';font-size:34px;line-height:1.3;margin:6px 0;color:var(--navy);letter-spacing:-.01em}
.pb h3{font-family:'Noto Sans KR';font-weight:700;font-size:19px;color:var(--navy);margin:1.6em 0 .5em}.pb h2{font-family:'Black Han Sans';font-size:25px;color:var(--navy);margin:1.8em 0 .5em;padding-top:.4em;border-top:2px solid var(--navy)}
.pb p{font-size:16.5px;color:#2c3239}.bc-info{background:#fff;border:1px solid var(--line);border-left:6px solid var(--stamp);border-radius:12px;padding:14px 18px;margin:1.2em 0}.bc-info h3{margin:0 0 8px!important;font-size:16px!important;font-family:'Noto Sans KR'!important;font-weight:700!important;color:var(--ink)!important}.bc-info table{border-collapse:collapse;width:100%}.bc-info th{width:84px;text-align:left;color:#6b7380;font-weight:500;padding:5px 0;vertical-align:top;font-size:14px}.bc-info td{padding:5px 0;font-size:14.5px}
.bc-summary{background:var(--sky);border-radius:12px;padding:14px 18px;margin:1.2em 0}.bc-tip{border:1.5px dashed var(--stamp);border-radius:12px;padding:12px 16px;color:#7b2f20;margin:1.2em 0;font-size:14.5px}
.bc-photo{margin:1em 0}.bc-photo img{border-radius:12px;width:100%;aspect-ratio:4/3;object-fit:cover}details.bc-toc{background:#fff!important;border:1px solid var(--line)!important}
"""
def a_post():
    return f"""<div class="top"><div class="in"><img src="img/avatar.jpg"><span class="logo">정보냥이</span><nav><a>홈</a><a>여행</a><a>맛집</a><a>소개</a></nav></div></div>
<div class="pwrap"><div class="phead"><div class="m">일본 · 후쿠오카 · 2025.10.27</div><h1>후쿠오카 2박 3일 맛집 여행: 스시 사카바·모츠나베·야키니쿠·츠케멘 먹거리 기록</h1></div><div class="pb">{post_body}</div></div>"""
# ---------------- B. 냥이의 식탁 ----------------
B_CSS=BASE+"""
:root{--butter:#FBEFC9;--tom:#D8402A;--esp:#2B1D16;--cream:#FFF8E3;--olive:#6E7A3A}
body{background:var(--butter);color:var(--esp);font-family:'Gowun Batang',serif;line-height:1.8}
.hd{max-width:1100px;margin:0 auto;padding:22px 24px 8px;display:flex;align-items:center;gap:14px}
.hd .logo{font-family:'Jua';font-size:34px;color:var(--tom)}.hd img{width:56px;height:56px;border-radius:50%;object-fit:cover}.hd nav{margin-left:auto;display:flex;gap:20px;font-family:'Jua';font-size:18px}
.wave{height:14px;background:radial-gradient(circle at 10px -2px,transparent 10px,var(--tom) 11px) 0 0/20px 14px repeat-x}
.wrap{max-width:1100px;margin:0 auto;padding:26px 24px;display:grid;grid-template-columns:1fr 270px;gap:36px}
.board{border:4px solid var(--esp);border-radius:22px;background:var(--cream);padding:26px;display:grid;grid-template-columns:260px 1fr;gap:28px;align-items:center;box-shadow:8px 8px 0 var(--tom)}
.plate{width:260px;height:260px;border-radius:50%;background-size:cover;background-position:center;border:8px solid #fff;box-shadow:0 0 0 3px var(--esp)}
.board h2{font-family:'Jua';font-size:34px;line-height:1.25;margin:4px 0 10px;color:var(--esp)}.board .tag{display:inline-block;background:var(--tom);color:#fff;font-family:'Jua';padding:3px 14px;border-radius:999px;font-size:15px}
.board p{margin:0;font-size:16px;color:#5a463a}.board .read{margin-top:16px;display:inline-block;font-family:'Jua';font-size:18px;border-bottom:3px solid var(--tom)}
.menu{margin-top:34px}.menu h3{font-family:'Jua';font-size:28px;margin:0 0 4px;color:var(--tom);display:flex;align-items:center;gap:10px}.menu h3:after{content:"";flex:1;border-top:3px double var(--esp)}
.yr{margin:26px 0 0}.item{display:flex;align-items:center;gap:14px;padding:10px 0}.item .t{width:62px;height:62px;border-radius:12px;background-size:cover;background-position:center;flex:none}
.item .n{font-size:17px;font-weight:700}.item .d{flex:1;border-bottom:2px dotted #8f7a68;transform:translateY(8px);min-width:20px}.item .p{font-family:'Jua';font-size:16px;color:var(--tom);white-space:nowrap}
.item .n{text-align:left}.item .k{display:block;font-size:13px;color:#7a6657;font-weight:400;margin-top:1px}
aside .box{background:var(--cream);border:3px solid var(--esp);border-radius:18px;padding:18px;margin-bottom:18px}aside .me{text-align:center}aside .me img{width:110px;height:110px;border-radius:50%;margin:0 auto 8px;border:4px solid var(--tom)}
aside h4{font-family:'Jua';font-size:20px;color:var(--tom);margin:0 0 8px}.chips{display:flex;flex-wrap:wrap;gap:8px}.chips span{border:2px solid var(--esp);border-radius:999px;padding:2px 12px;font-size:14px;background:#fff}
@media(max-width:820px){.wrap{grid-template-columns:1fr;padding:16px}.board{grid-template-columns:1fr;box-shadow:5px 5px 0 var(--tom);padding:18px}.plate{width:180px;height:180px;margin:0 auto}.board h2{font-size:27px}.hd nav{display:none}.item .n{flex:1 1 auto;white-space:normal}.item .d{display:none}.item{justify-content:space-between}.item .t{width:54px;height:54px}}
"""
def b_home():
    h=P[0]
    yrs={}
    for p in P[1:]: yrs.setdefault(p[5][:4],[]).append(p)
    menu="".join(f'<div class="yr"><h3>{y}</h3>'+"".join(f'<a class="item"><div class="t" style="background-image:url(img/{p[0]}.jpg)"></div><span class="n">{p[1].replace(" 맛집 여행","")}<span class="k">{p[8]}</span></span><i class="d"></i><span class="p">{p[5][5:]}</span></a>' for p in ps)+'</div>' for y,ps in yrs.items())
    return f"""<div class="hd"><img src="img/avatar.jpg"><span class="logo">정보냥이</span><nav><a>홈</a><a>여행</a><a>맛집</a><a>소개</a></nav></div><div class="wave"></div>
<div class="wrap"><main><a class="board"><div class="plate" style="background-image:url(img/{h[0]}.jpg)"></div><div><span class="tag">새로 올린 메뉴</span><h2>{h[1]}: 딤섬부터 와이탄 야경까지</h2><p>점도덕 딤섬, 라오지스 가정식, 난샹 샤오룽바오를 먹고 예원과 디즈니랜드를 걸었어요.</p><span class="read">차림표 보기</span></div></a>
<div class="menu"><h3>지난 메뉴판</h3>{menu}</div></main>
<aside><div class="box me"><img src="img/avatar.jpg"><h4>정보냥이</h4><p style="margin:0;font-size:14px">먹은 것부터 기록해요.</p></div>
<div class="box"><h4>나라별 메뉴</h4><div class="chips"><span>일본 3</span><span>한국 3</span><span>중국 1</span><span>대만 1</span><span>베트남 1</span><span>인도네시아 1</span></div></div>
<div class="box"><h4>갈래</h4><div class="chips"><span>맛집</span><span>여행</span></div></div></aside></div>"""
B_POST=B_CSS+"""
.pwrap{max-width:740px;margin:0 auto;padding:28px 22px}.phead{margin-bottom:10px}.phead .m{display:inline-block;background:var(--tom);color:#fff;font-family:'Jua';padding:3px 14px;border-radius:999px;font-size:15px}.phead h1{font-family:'Jua';font-size:34px;line-height:1.3;margin:12px 0 0}
.pb h2{font-family:'Jua';font-size:27px;color:var(--tom);margin:1.8em 0 .4em;display:flex;gap:10px;align-items:center}.pb h2:after{content:"";flex:1;border-top:3px double var(--esp)}.pb h3{font-family:'Jua';font-size:21px;margin:1.5em 0 .4em}
.pb p{font-size:17px}.bc-info{background:var(--cream);border:3px solid var(--esp);border-radius:16px;padding:14px 18px;margin:1.2em 0;box-shadow:5px 5px 0 var(--tom)}.bc-info h3{margin:0 0 8px!important;font-size:18px!important;color:var(--tom)}.bc-info table{width:100%;border-collapse:collapse}.bc-info th{width:84px;text-align:left;font-family:'Jua';font-weight:400;color:var(--olive);padding:5px 0;vertical-align:top}.bc-info td{padding:5px 0;font-size:15px}
.bc-summary{background:#fff;border:3px dashed var(--esp);border-radius:16px;padding:14px 18px;margin:1.2em 0}.bc-tip{background:var(--tom);color:#fff;border-radius:14px;padding:12px 16px;margin:1.2em 0;font-size:15px}
.bc-photo{margin:1em 0}.bc-photo img{border-radius:18px;width:100%;aspect-ratio:4/3;object-fit:cover;border:4px solid #fff;box-shadow:0 0 0 3px var(--esp)}details.bc-toc{background:var(--cream)!important;border:3px solid var(--esp)!important}
"""
def b_post():
    return f"""<div class="hd"><img src="img/avatar.jpg"><span class="logo">정보냥이</span><nav><a>홈</a><a>여행</a><a>맛집</a><a>소개</a></nav></div><div class="wave"></div>
<div class="pwrap"><div class="phead"><span class="m">일본 · 후쿠오카 · 2025.10.27</span><h1>후쿠오카 2박 3일 맛집 여행: 스시 사카바·모츠나베·야키니쿠·츠케멘 먹거리 기록</h1></div><div class="pb">{post_body}</div></div>"""
# ---------------- C. 냥이 일기장 ----------------
C_CSS=BASE+"""
:root{--peach:#FFB48A;--mint:#BFE3D0;--ink:#1D1D1F;--soft:#F7F5F2}
body{background:#fff;color:var(--ink);font-family:'Gowun Dodum',sans-serif;line-height:1.75}
.hd{max-width:1180px;margin:0 auto;padding:22px 28px;display:flex;align-items:center;gap:12px}.hd .logo{font-family:'Gowun Batang';font-weight:700;font-size:26px}.hd nav{margin-left:auto;display:flex;gap:26px;font-size:15px}.hd img{width:40px;height:40px;border-radius:50%}
.hero{max-width:1180px;margin:0 auto;padding:6px 28px 26px;display:grid;grid-template-columns:5fr 6fr;gap:34px;align-items:end}
.hero .say{font-family:'Gamja Flower';font-size:46px;line-height:1.15;position:relative;padding-bottom:10px}.hero .say mark{background:linear-gradient(transparent 62%,var(--peach) 62%)}
.hero .cat{width:120px;margin:6px 0 0 4px}.hero .note{font-size:15px;color:#555;max-width:340px}
.cover{border-radius:22px;aspect-ratio:16/11;background-size:cover;background-position:center;position:relative}.cover .cap{position:absolute;left:16px;bottom:16px;background:#fff;border-radius:14px;padding:10px 16px;max-width:75%}.cover .cap b{font-family:'Gowun Batang';font-size:18px;display:block;line-height:1.35}.cover .cap small{color:#666;font-size:13px}
.bar{max-width:1180px;margin:8px auto 0;padding:0 28px;display:flex;gap:10px;flex-wrap:wrap}.bar span{padding:6px 16px;border-radius:999px;background:var(--soft);font-size:14px}.bar span.on{background:var(--ink);color:#fff}
.gal{max-width:1180px;margin:20px auto 50px;padding:0 28px;columns:3;column-gap:20px}
.card{break-inside:avoid;margin:0 0 22px;display:block}.card .ph{border-radius:18px;background-size:cover;background-position:center}
.card h3{font-family:'Gowun Batang';font-size:17px;margin:10px 2px 2px;line-height:1.4}.card .memo{font-family:'Gamja Flower';font-size:19px;color:#c4673a;margin:0 2px;letter-spacing:0;word-break:keep-all;line-height:1.35}.card .m{font-size:12.5px;color:#777;margin:0 2px}
@media(max-width:820px){.hero{grid-template-columns:1fr;gap:16px;padding:0 18px 18px}.hero .say{font-size:36px}.gal{columns:2;column-gap:12px;padding:0 14px}.hd nav{display:none}.hd{padding:16px 18px}.bar{padding:0 18px}.cover .cap{max-width:88%}}
"""
HEIGHTS={"shanghai":1.3,"fukuoka":1.0,"danang":1.12,"japan":1.25,"jeju":1.1,"bali":1.3,"taiwan":1.0,"yangyang":1.15,"yeosu":1.3,"tokyo":1.1}
def c_home():
    h=P[0]
    cards="".join(f'<a class="card"><div class="ph" style="background-image:url(img/{p[0]}.jpg);aspect-ratio:1/{HEIGHTS[p[0]]}"></div><h3>{p[1]}</h3><div class="memo">{p[8]}</div><div class="m">{p[4]} · {p[6]} · {p[5]}</div></a>' for p in P[1:])
    return f"""<div class="hd"><img src="img/avatar.jpg"><span class="logo">정보냥이</span><nav><a>홈</a><a>여행</a><a>맛집</a><a>소개</a></nav></div>
<div class="hero"><div><div class="say">오늘도 <mark>맛있게</mark><br>다녀왔어요</div><img class="cat" src="img/cat_cutout.png"><p class="note">먹은 곳과 걸은 곳을 주소까지 적어 두는 여행 노트예요.</p></div>
<a class="cover" style="background-image:url(img/{h[0]}.jpg)"><div class="cap"><b>{h[1]}</b><small>{h[4]} · {h[6]} · {h[5]}</small></div></a></div>
<div class="bar"><span class="on">전체</span><span>여행</span><span>맛집</span><span>일본</span><span>한국</span><span>중국</span><span>대만</span><span>베트남</span></div>
<div class="gal">{cards}</div>"""
C_POST=C_CSS+"""
.pwrap{max-width:720px;margin:0 auto;padding:10px 22px 40px}.phead h1{font-family:'Gowun Batang';font-size:34px;line-height:1.35;margin:6px 0 0;letter-spacing:-.02em}.phead .m{font-family:'Gamja Flower';font-size:22px;color:#c4673a}
.pb h2{font-family:'Gowun Batang';font-size:26px;margin:2em 0 .5em;padding:.3em 0 0;border-top:1px solid #ddd}.pb h3{font-family:'Gowun Batang';font-size:20px;margin:1.6em 0 .4em}
.pb p{font-size:16.5px}.bc-info{background:var(--soft);border-radius:16px;padding:14px 18px;margin:1.2em 0}.bc-info h3{margin:0 0 8px!important;font-size:16px!important}.bc-info table{width:100%;border-collapse:collapse}.bc-info th{width:84px;text-align:left;font-weight:700;color:#c4673a;padding:5px 0;vertical-align:top;font-size:14px}.bc-info td{padding:5px 0;font-size:14.5px}
.bc-summary{background:var(--mint);border-radius:16px;padding:14px 18px;margin:1.2em 0}.bc-tip{background:#FFF0E6;border-radius:14px;padding:12px 16px;margin:1.2em 0;font-size:14.5px}
.bc-photo{margin:1em 0}.bc-photo img{border-radius:18px;width:100%;aspect-ratio:4/3;object-fit:cover}details.bc-toc{background:var(--soft)!important;border:0!important}
"""
def c_post():
    return f"""<div class="hd"><img src="img/avatar.jpg"><span class="logo">정보냥이</span><nav><a>홈</a><a>여행</a><a>맛집</a><a>소개</a></nav></div>
<div class="pwrap"><div class="phead"><div class="m">일본 · 후쿠오카 · 2025.10.27</div><h1>후쿠오카 2박 3일 맛집 여행: 스시 사카바·모츠나베·야키니쿠·츠케멘 먹거리 기록</h1></div><div class="pb">{post_body}</div></div>"""
F_A=fonts("black-han-sans/korean-400.css","noto-sans-kr/korean-400.css","noto-sans-kr/korean-700.css","noto-sans-kr/korean-500.css")
F_B=fonts("jua/korean-400.css","gowun-batang/korean-400.css","gowun-batang/korean-700.css")
F_C=fonts("gowun-batang/korean-700.css","gowun-dodum/korean-400.css","gamja-flower/korean-400.css")
open(f"{D}/a_home.html","w").write(doc("A",A_CSS,F_A,a_home()))
open(f"{D}/a_post.html","w").write(doc("A",A_POST,F_A,a_post()))
open(f"{D}/b_home.html","w").write(doc("B",B_CSS,F_B,b_home()))
open(f"{D}/b_post.html","w").write(doc("B",B_POST,F_B,b_post()))
open(f"{D}/c_home.html","w").write(doc("C",C_CSS,F_C,c_home()))
open(f"{D}/c_post.html","w").write(doc("C",C_POST,F_C,c_post()))
print("ok")
