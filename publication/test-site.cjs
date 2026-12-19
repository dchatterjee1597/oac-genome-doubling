// Exercise only the public files, including under a repository-style subpath.
const assert=require('node:assert/strict'),fs=require('node:fs'),http=require('node:http');
const {join}=require('node:path'),{chromium}=require('playwright');
const site=join(__dirname,'../site');
const files=['.nojekyll','genes.html','index.html','report.pdf','rna.html','slides.pdf'];
assert.deepEqual(fs.readdirSync(site).sort(),files);
const host=http.createServer((req,res)=>{
  const file=req.url.split('/oac-refactor/')[1];
  if(file===undefined||file&&!files.includes(file))return res.writeHead(404).end();
  res.setHeader('Content-Type',file.endsWith('.pdf')?'application/pdf':'text/html;charset=utf-8');
  res.end(fs.readFileSync(join(site,file||'index.html')));
});
host.listen(0,'127.0.0.1',async()=>{
 let browser;
 try{
  const root='http://127.0.0.1:'+host.address().port+'/oac-refactor/';
  browser=await chromium.launch({headless:true,executablePath:process.env.OAC_CHROME||
    (process.platform==='win32'?'C:/Program Files/Google/Chrome/Application/chrome.exe':undefined)});
  const errors=[];
  for(const width of [390,1366,320,820]){
    const p=await browser.newPage({viewport:{width,height:860},hasTouch:width<900});
    p.on('pageerror',e=>errors.push(e.message));
    p.setDefaultTimeout(3500);
    await p.route('**/*',r=>r.request().url().startsWith(root)?r.continue():r.abort());
    await p.goto(root+'#/26');
    const go=async n=>{
      await p.selectOption('#jump',String(n-1));
      await p.waitForSelector('.present:nth-child('+n+')');
    };
    await p.waitForSelector('.present #cut');
    for(let n=1;n<=42;n++){
      await go(n);
      const s=await p.evaluate(()=>{
        const slide=document.querySelector('section.present');
        const rect=slide.getBoundingClientRect(),body=slide.querySelector('.words p:not(.reading-tip)');
        return {width:document.documentElement.scrollWidth,height:rect.height,
          font:parseFloat(getComputedStyle(body).fontSize)*body.getBoundingClientRect().width/body.offsetWidth,
          ratio:rect.width/rect.height,space:(slide.querySelector('footer')?.getBoundingClientRect().top||rect.bottom)-slide.querySelector('.content').getBoundingClientRect().bottom};
      });
      assert(s.width<=width+1&&s.height<5000&&s.font>=17&&s.space>=-1,JSON.stringify({width,n,s}));
      if(width>850)assert(Math.abs(s.ratio-16/9)<.001);
    }
    console.log(width,'all 42 slides fit');
    await go(27);
    await p.locator('#cut').press('End');
    assert.match(await p.innerText('#passing'),/1 of 8/);
    await p.selectOption('#rule',{index:1});
    assert.match(await p.innerText('#passing'),/2 of 8/);
    await p.click('#mode');await p.click('#mode');
    assert.equal(await p.inputValue('#cut'),'49');
    await go(15);await p.locator('#total').press('End');
    assert.match(await p.innerText('#difference'),/2,000/);
    await go(22);await p.selectOption('#cohort','3');
    assert.match(await p.innerText('.present .switch>figure'),/19 libraries/);
    await go(33);
    const key=p.locator('.genes button').first();
    if(width<900)await key.tap();else await key.press('Enter');
    assert.equal(await p.locator('.edges.muted').count(),2);
    await p.click('#show');await p.waitForSelector('#notes[open]');await p.keyboard.press('Escape');
    await p.click('#explore');await p.waitForSelector('#guide[open]');
    for(const name of ['slides.pdf','report.pdf']){
      const [d]=await Promise.all([p.waitForEvent('download'),p.click('#guide a[href="'+name+'"]')]);
      assert(fs.readFileSync(await d.path()).equals(fs.readFileSync(join(site,name))));
    }
    await p.click('#guide a[href="rna.html"]');
    for(const demo of ['rna','genes']){
      await p.waitForSelector(demo==='rna'?'#pc circle':'#chart .bar');
      assert.match(await p.innerText('header'),/Fictional data/);
      assert(await p.evaluate(()=>document.documentElement.scrollWidth<=innerWidth));
      if(width===1366&&process.argv.includes('--previews')){
        const target=p.locator(demo==='rna'?'#pc':'#chart');
        await target.screenshot({path:join(__dirname,demo+'-preview.png')});
      }
      if(demo==='rna'){
        assert.equal(await p.locator('#pc circle').count(),12);
        const target=p.locator('#pc circle').nth(2);
        const id=await target.getAttribute('data-id');
        await target.press('Enter');
        assert.equal(await p.inputValue('#library'),id);
        assert.equal(await p.evaluate(()=>document.activeElement.dataset.id),id);
        await p.locator('.cell').first().press('ArrowRight');await p.keyboard.press('Enter');
        assert.match(await p.innerText('#pairinfo'),/r =/);
        await p.locator('#views button').last().click();
        assert.equal(await p.locator('#pc circle').count(),6);
        await p.selectOption('#method','ratio_');
        await p.click('.toplinks a[href="genes.html"]');
      }else{
        assert.equal(await p.locator('#gene option').count(),23);
        await p.selectOption('#scale','1');await p.locator('[data-bar="1"]').press('Enter');
        assert.match(await p.innerText('#detail'),/L02/);
        await p.selectOption('#family','stricter');
        await p.fill('#search','no-matches-here');
        assert.match(await p.innerText('#hits'),/No displayed/);
        await p.click('.toplinks a[href="index.html"]');
        await p.waitForSelector('section.present');
      }
    }
    await p.close();
  }
  assert.deepEqual(errors,[]);console.log('Navigation, demos, controls and PDF downloads passed.');
 }finally{if(browser)await browser.close();host.close()}
});
