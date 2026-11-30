#!/usr/bin/env python3
"""theme-fixed.xml (기존 정상 동작 테마) + theme-a.css (냥이의 여권) -> theme-a.xml"""
import base64,re,sys,xml.etree.ElementTree as ET
B="/home/user/bigcastle/blog-theme/"
L=open(B+"theme-fixed.xml",encoding="utf-8").read().split("\n")
assert L[2656].startswith("/* ===== 맛집·여행 블로그") and L[2786].startswith("]]></b:skin>"), "CSS 블록 위치가 다릅니다"
css=open(B+"theme-a.css",encoding="utf-8").read().rstrip("\n").split("\n")
def uri(path,mime): return f"data:{mime};base64,"+base64.b64encode(open(path,"rb").read()).decode()
css="\n".join(css).replace("__CAT_HEADER__",uri(B+"assets/cat3d/cat_header.webp","image/webp")).replace("__CAT_AVATAR__",uri(B+"assets/cat3d/cat_avatar.webp","image/webp"))
assert "&" not in css.replace("&amp;",""), "CSS에 & 문자가 있습니다"
out=L[:2656]+css.split("\n")+L[2786:]
x="\n".join(out)
# 글꼴: Noto Serif KR 대신 Black Han Sans
a="<link href='https://fonts.googleapis.com/css2?family=Noto+Serif+KR:wght@600;700' rel='stylesheet'/>"
assert a in x; x=x.replace(a,"<link href='https://fonts.googleapis.com/css2?family=Black+Han+Sans' rel='stylesheet'/>")
# 대표 글: 탑승권 구조
fp=x.index("id='FeaturedPost1'")
old="""<b:include cond='data:this.postDisplay.showTitle' name='snippetedPostTitle'/>
          <b:include name='headerByline'/>
          <b:include cond='data:this.postDisplay.showFeaturedImage and data:post.featuredImage' data='post' name='snippetedPostThumbnail'/>
          <b:include cond='data:this.postDisplay.showSnippet' data='post' name='postSnippet'/>
          <b:include data='post' name='postFooter'/>"""
new="""<div class='bc-pass'>
          <b:include cond='data:this.postDisplay.showFeaturedImage and data:post.featuredImage' data='post' name='snippetedPostThumbnail'/>
          <div class='bc-pass-info'>
          <b:include cond='data:this.postDisplay.showTitle' name='snippetedPostTitle'/>
          <b:include name='headerByline'/>
          <b:include cond='data:this.postDisplay.showSnippet' data='post' name='postSnippet'/>
          <b:include data='post' name='postFooter'/>
          </div>
          </div>"""
i=x.index(old,fp); x=x[:i]+new+x[i+len(old):]
# 목록 썸네일: 4:3 카드 이미지
o2="imageSizes: [32, 64, 128, 256],                                     imageRatio: &quot;1:1&quot;,                                     sourceSizes: &quot;(max-width: 800px) 20vw, 128px&quot;"
b1=x.index("<b:widget id='Blog1'")           # 내장 기본 서식(defaultmarkups)은 건드리지 않고 Blog1 위젯 안에서만 변경
i2=x.index(o2,b1)
x=x[:i2]+"imageSizes: [256, 512, 945],                                     imageRatio: &quot;4:3&quot;,                                     sourceSizes: &quot;(max-width: 600px) 46vw, 360px&quot;"+x[i2+len(o2):]
# 나라별 도장 위젯(Label2): Label1 복제
s=x.index("<b:widget id='Label1'"); e=x.index("</b:widget>",s)+len("</b:widget>")
blk0=x[s:e]
blk=(blk0.replace("<b:widget-setting name='selectedLabelsList'>맛집,여행</b:widget-setting>","<b:widget-setting name='selectedLabelsList'/>")
         .replace("<b:widget-setting name='showType'>SELECTED</b:widget-setting>","<b:widget-setting name='showType'>ALL</b:widget-setting>"))
assert blk!=blk0
x=x[:s]+blk+x[e:]; e=s+len(blk)
b2=(blk.replace("id='Label1'","id='Label2'").replace("title='카테고리'","title='여권 도장'")
       )
assert b2!=blk and "여권 도장" in b2
x=x[:e]+"\n        "+b2+x[e:]
ET.fromstring(x.encode("utf-8"))   # XML 정상 여부 확인
open(B+"theme-a.xml","w",encoding="utf-8").write(x)
# 진단 1: 새 CSS만 적용(구조·위젯·글꼴 변경 없음)
y="\n".join(L[:2656]+css.split("\n")+L[2786:])
y=y.replace("가장 최근에","가장 최근에")
ET.fromstring(y.encode("utf-8"))
open(B+"theme-a-css-only.xml","w",encoding="utf-8").write(y)
print("OK",len(x),"bytes")
