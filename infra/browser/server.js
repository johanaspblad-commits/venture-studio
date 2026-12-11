// Läsbrowser för agenterna: renderar en sida i headless Chromium och returnerar texten.
// Bara internt (http://browser:3000), aldrig exponerad via Caddy.
// GET /text?url=...&wait=ms  -> sidans synliga text (max 120 000 tecken)
// GET /links?url=...          -> länkar på sidan (text<TAB>url), max 400
const http = require('http');
const { chromium } = require('playwright-core');

let browser;
let active = 0;
const MAX_ACTIVE = 2;

async function getBrowser() {
  if (!browser || !browser.isConnected()) {
    browser = await chromium.launch({ args: ['--no-sandbox', '--disable-dev-shm-usage'] });
  }
  return browser;
}

async function render(url, mode, waitMs) {
  const b = await getBrowser();
  const ctx = await b.newContext({
    locale: 'sv-SE',
    userAgent: 'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
    viewport: { width: 1366, height: 900 },
  });
  // Tacka nej till Googles samtyckessida (Chrome Web Store, YouTube) så att innehållet visas.
  await ctx.addCookies([
    { name: 'SOCS', value: 'CAESEwgDEgk0ODE3Nzk3MjQaAmVuIAEaBgiA_LyaBg', domain: '.google.com', path: '/' },
    { name: 'SOCS', value: 'CAESEwgDEgk0ODE3Nzk3MjQaAmVuIAEaBgiA_LyaBg', domain: '.youtube.com', path: '/' },
    { name: 'CONSENT', value: 'PENDING+987', domain: '.google.com', path: '/' },
    { name: 'CONSENT', value: 'PENDING+987', domain: '.youtube.com', path: '/' },
  ]);
  const page = await ctx.newPage();
  try {
    const resp = await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 45000 });
    await page.waitForLoadState('networkidle', { timeout: 15000 }).catch(() => {});
    if (waitMs) await page.waitForTimeout(Math.min(waitMs, 15000));
    // Scrolla lite så att listor som laddas vid scroll hinner visas.
    for (let i = 0; i < 4; i++) {
      await page.mouse.wheel(0, 2500);
      await page.waitForTimeout(600);
    }
    const status = resp ? resp.status() : 0;
    const finalUrl = page.url();
    let body;
    if (mode === 'links') {
      const links = await page.$$eval('a[href]', as => as.map(a => (a.innerText || '').trim().replace(/\s+/g, ' ').slice(0, 120) + '\t' + a.href));
      body = [...new Set(links)].slice(0, 400).join('\n');
    } else {
      body = (await page.evaluate(() => document.body ? document.body.innerText : '')).slice(0, 120000);
    }
    return `STATUS ${status}\nURL ${finalUrl}\nTITLE ${await page.title()}\n\n${body}`;
  } finally {
    await ctx.close().catch(() => {});
  }
}

http.createServer(async (req, res) => {
  const u = new URL(req.url, 'http://x');
  if (u.pathname === '/health') { res.end('ok'); return; }
  const target = u.searchParams.get('url');
  if (!['/text', '/links'].includes(u.pathname) || !target || !/^https?:\/\//.test(target)) {
    res.statusCode = 400; res.end('Använd /text?url=https://... eller /links?url=https://...'); return;
  }
  if (active >= MAX_ACTIVE) { res.statusCode = 429; res.end('Upptagen, försök igen om en stund'); return; }
  active++;
  try {
    const out = await render(target, u.pathname.slice(1), Number(u.searchParams.get('wait') || 0));
    res.setHeader('content-type', 'text/plain; charset=utf-8');
    res.end(out);
  } catch (e) {
    res.statusCode = 502; res.end('FEL ' + String(e && e.message || e).slice(0, 500));
  } finally { active--; }
}).listen(3000, () => {
  console.log('browser lyssnar på 3000');
  selfTest();
});

// Självtest vid start: skriver resultat till /status/browser-test.txt (syns på /studio-status/).
async function selfTest() {
  const fs = require('fs');
  const urls = [
    'https://chromewebstore.google.com/detail/session-buddy/edacconmaakjimmfgnblocblbcdcpbko/reviews',
    'https://gumroad.com/discover?query=notion%20template',
    'https://www.etsy.com/search?q=budget%20template',
    'https://wordpress.org/plugins/browse/popular/',
  ];
  let out = 'Självtest ' + new Date().toISOString() + '\n';
  for (const url of urls) {
    try {
      const t = await render(url, 'text', 2000);
      out += '\n=== ' + url + '\n' + t.slice(0, 700) + '\n';
    } catch (e) { out += '\n=== ' + url + '\nFEL ' + String(e.message || e).slice(0, 300) + '\n'; }
  }
  try { fs.writeFileSync('/status/browser-test.txt', out); } catch (e) { console.log(out); }
}
