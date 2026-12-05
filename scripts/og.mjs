// Vyrobí public/og.png (1200×630) — náhled pro sdílení odkazu (Open Graph).
// Spuštění:  make og   (CHROME_PATH=… jako u e2e). Obrázek je v gitu, takže
// se generuje jen při změně vzhledu. Žádná osobní data — čipy jsou vymyšlené.
import puppeteer from 'puppeteer-core';
import fs from 'node:fs';
import { fileURLToPath } from 'node:url';

const ROOT = fileURLToPath(new URL('..', import.meta.url));
const CHROME = process.env.CHROME_PATH || ['/usr/bin/google-chrome', '/usr/bin/google-chrome-stable', '/usr/bin/chromium-browser',
  '/usr/bin/chromium', '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'].find((p) => fs.existsSync(p));
if (!CHROME) { console.error('Chrome/Chromium nenalezen — nastav CHROME_PATH.'); process.exit(1); }

const HTML = `<!doctype html><meta charset="utf-8"><style>
  * { box-sizing: border-box; margin: 0; }
  body { width: 1200px; height: 630px; overflow: hidden; color: #e8edf2; background: #070809;
    font-family: -apple-system, "Segoe UI", Inter, Roboto, "Helvetica Neue", Arial, sans-serif;
    display: flex; flex-direction: column; align-items: center; justify-content: center; text-align: center; position: relative; }
  body::before { content: ""; position: absolute; inset: 0;
    background: radial-gradient(900px 520px at 50% -8%, rgba(56,232,200,.20), transparent 62%),
      radial-gradient(700px 460px at 100% 105%, rgba(255,92,108,.16), transparent 58%); }
  body::after { content: ""; position: absolute; inset: 0; opacity: .55;
    background-image: linear-gradient(rgba(255,255,255,.035) 1px, transparent 1px), linear-gradient(90deg, rgba(255,255,255,.035) 1px, transparent 1px);
    background-size: 46px 46px; -webkit-mask-image: radial-gradient(circle at 50% 40%, #000 0%, transparent 78%); }
  .in { position: relative; z-index: 1; padding: 0 60px; }
  .eye { font-family: ui-monospace, "DejaVu Sans Mono", Menlo, monospace; font-size: 22px; letter-spacing: .32em; color: #38e8c8;
    text-transform: uppercase; display: inline-flex; align-items: center; gap: 14px; margin-bottom: 30px; }
  .dot { width: 12px; height: 12px; border-radius: 50%; background: #38e8c8; box-shadow: 0 0 16px #38e8c8; }
  h1 { font-size: 104px; line-height: .98; font-weight: 800; letter-spacing: -0.035em; color: #fff; }
  h1 span { color: #ff5c6c; }
  .chips { display: flex; flex-wrap: wrap; justify-content: center; gap: 14px; margin-top: 44px; }
  .chip { font-family: ui-monospace, "DejaVu Sans Mono", Menlo, monospace; font-size: 26px; font-weight: 600; padding: 12px 22px;
    border-radius: 999px; border: 1px solid rgba(255,92,108,.45); background: rgba(255,92,108,.09); }
  .url { position: absolute; bottom: 30px; left: 0; right: 0; z-index: 1; font-family: ui-monospace, "DejaVu Sans Mono", Menlo, monospace;
    font-size: 22px; color: #8b95a3; letter-spacing: .08em; }
</style>
<div class="in">
  <div class="eye"><span class="dot"></span>igy.cz · I Google You</div>
  <h1>Think you're here <span>anonymously?</span></h1>
  <div class="chips">
    <div class="chip">your city</div><div class="chip">your ISP</div><div class="chip">your device</div>
    <div class="chip">your fingerprint</div>
  </div>
</div>
<div class="url">www.igy.cz — see what your browser silently reveals</div>`;

const browser = await puppeteer.launch({ executablePath: CHROME, headless: 'new' });
const page = await browser.newPage();
await page.setViewport({ width: 1200, height: 630, deviceScaleFactor: 1 });
await page.setContent(HTML, { waitUntil: 'load' });
await page.screenshot({ path: ROOT + 'public/og.png', type: 'png' });
await browser.close();
console.log('→ public/og.png');
