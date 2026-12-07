// The web's database when its worker cannot start: prints what the worker says and what the page chose. [mode]: ok | nowasm (serve a copy without sqlite3.wasm) | idbversion (a store of another version) | noworker (a copy without sqflite_sw.js)
import puppeteer from 'puppeteer-core'
const [url, mode] = process.argv.slice(2)
const browser = await puppeteer.launch({ executablePath: process.env.CHROME || '/usr/bin/google-chrome', headless: 'new', args: ['--no-sandbox'] })
browser.on('targetcreated', async (t) => {
  if (t.type() === 'shared_worker' || t.type() === 'worker') {
    try { const w = await t.worker(); w.on('console', (m) => console.log('[worker]', m.text().slice(0, 160))) } catch (e) { console.log('worker attach', e.message) }
  }
})
const page = await browser.newPage()
page.on('console', (m) => console.log('[page]', m.text().slice(0, 300))); page.on('pageerror', (e) => console.log('[pageerror]', String(e).slice(0, 600)))
if (mode === 'idbversion') {
  await page.goto(url + 'version.json')
  await page.evaluate(() => new Promise((ok) => { const r = indexedDB.open('sqflite_databases', 7); r.onupgradeneeded = () => r.result.createObjectStore('x'); r.onsuccess = () => { r.result.close(); ok() } }))
}
await page.goto(url, { waitUntil: 'networkidle2' })
await new Promise((r) => setTimeout(r, 30000))
const diag = await page.evaluate(async () => {
  const out = {}
  try { const r = await fetch('sqlite3.wasm'); out.wasm = r.status + ' ' + r.headers.get('content-type') + ' ' + (await r.arrayBuffer()).byteLength } catch (e) { out.wasm = 'fetch failed ' + e }
  try { out.dbs = (await indexedDB.databases()).map((d) => d.name + '@' + d.version) } catch (e) { out.dbs = '' + e }
  out.store = localStorage.getItem('lightlib.dbStore')
  const name = out.store || 'sqflite_databases'
  out.files = !(await indexedDB.databases()).some((d) => d.name === name) ? 'no store' : await new Promise((ok) => { const r = indexedDB.open(name); r.onsuccess = () => { const db = r.result; if (!db.objectStoreNames.contains('files')) { ok('no files store'); return } const t = db.transaction('files').objectStore('files').getAll(); t.onsuccess = () => ok(t.result.map((f) => f.name + ':' + f.length).join(',')) }; r.onerror = () => ok('err ' + r.error) })
  return out
})
console.log('DIAG', JSON.stringify(diag))
await page.screenshot({ path: '/tmp/dbfail_' + mode + '.png' })
console.log('BANNER', await page.evaluate(() => document.body.innerText.slice(0, 50)))
await browser.close()
