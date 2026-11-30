const { chromium } = require('playwright');
(async()=>{
  const view=process.argv[2]||'full', w=+process.argv[3]||1400, h=+process.argv[4]||1400, out=process.argv[5]||`cat_${view}.png`, sh=process.argv[6]||'1';
  const b=await chromium.launch({args:['--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist','--use-gl=angle']});
  const p=await b.newPage({viewport:{width:w,height:h}});
  p.on('console',m=>console.log('console:',m.text())); p.on('pageerror',e=>console.log('err:',e.message));
  await p.goto(`http://127.0.0.1:8765/cat.html?view=${view}&w=${w}&h=${h}&shadow=${sh}&notail=${process.argv[7]||0}`);
  await p.waitForFunction(()=>document.title==='done',{timeout:90000});
  await p.screenshot({path:out,omitBackground:true});
  await b.close();
})();
