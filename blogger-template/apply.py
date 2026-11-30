#!/usr/bin/env python3
"""백업된 글 본문(blogger-backup/<id>.html)에 디자인을 입혀 blogger-template/out/<id>.html 로 저장한다.
API 호출은 하지 않는다. 몇 번 실행해도 결과가 같다(표식 주석으로 이전 적용분을 걷어낸 뒤 다시 적용).
사용법: python3 blogger-template/apply.py [id ...]   (id 생략 시 전체)"""
import re, sys, pathlib
root = pathlib.Path(__file__).resolve().parent.parent
css = (root/'blogger-template'/'bc-style.css').read_text(encoding='utf-8')
css = re.sub(r'/\*.*?\*/', '', css, flags=re.S)
css = re.sub(r'\s*\n\s*', '', css).strip()
OPEN, CLOSE = '<!--bc-wrap-->', '<!--/bc-wrap-->'

def transform(html):
    # 이전 적용분 제거
    m = re.search(re.escape(OPEN)+r'.*?<div class="bc-post">(.*)</div>'+re.escape(CLOSE), html, flags=re.S)
    if m: html = m.group(1)
    # 목차의 인라인 스타일 제거(스타일은 CSS로 이관)
    def strip(m): return re.sub(r' style="[^"]*"', '', m.group(0))
    html = re.sub(r'<!--bc-toc-->.*?<!--/bc-toc-->', strip, html, flags=re.S)
    return f'{OPEN}<style>{css}</style><div class="bc-post">{html.strip()}</div>{CLOSE}'

if __name__ == '__main__':
    out = root/'blogger-template'/'out'; out.mkdir(exist_ok=True)
    ids = sys.argv[1:] or [p.stem for p in (root/'blogger-backup').glob('[0-9]*.html')]
    for i in ids:
        src = (root/'blogger-backup'/f'{i}.html').read_text(encoding='utf-8')
        (out/f'{i}.html').write_text(transform(src), encoding='utf-8')
        print('ok', i)
