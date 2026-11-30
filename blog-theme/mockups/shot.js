const { chromium } = require('playwright');
(async()=>{
  const b = await chromium.launch();
  for (const k of ['a','b','c']) {
    for (const [name,w,h,file] of [['home_d',1200,900,`${k}_home.html`],['home_m',390,844,`${k}_home.html`],['post_d',820,900,`${k}_post.html`]]) {
      const ctx = await b.newContext({viewport:{width:w,height:h},deviceScaleFactor:1});
      const p = await ctx.newPage();
      await p.goto('file://'+process.cwd()+'/'+file);
      await p.waitForTimeout(1500);
      await p.evaluate(()=>document.fonts.ready);
      const full = await p.evaluate(()=>document.documentElement.scrollHeight);
      await p.screenshot({path:`${k}_${name}.png`, fullPage:true, clip:{x:0,y:0,width:w,height:Math.min(full, name==='post_d'?1900:(name==='home_m'?2200:1700))}});
      await ctx.close();
    }
  }
  await b.close();
})();
