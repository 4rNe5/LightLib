// For each section of an unpacked EPUB: foliate-js's own CFIs (epubcfi.js,
// as the reader uses it) for sample points of the text, by global text
// offset, so the Java port can be held against them.
import { JSDOM } from 'jsdom'
import fs from 'node:fs'
import path from 'node:path'
import * as CFI from './epubcfi.js'

const [dir, out, perSection = '40'] = process.argv.slice(2)
const { window } = new JSDOM('')
const parser = new window.DOMParser()
const read = p => fs.readFileSync(path.join(dir, p), 'utf8').replace(/^﻿/, '')
const resolve = (base, href) => path.posix.normalize(path.posix.join(path.posix.dirname(base), decodeURIComponent(href.split('#')[0])))

const container = parser.parseFromString(read('META-INF/container.xml'), 'application/xml')
const opfPath = container.getElementsByTagNameNS('*', 'rootfile')[0].getAttribute('full-path')
const opf = parser.parseFromString(read(opfPath), 'application/xml')
const items = new Map([...opf.getElementsByTagNameNS('*', 'item')].map(i => [i.getAttribute('id'), i]))
const itemrefs = [...opf.getElementsByTagNameNS('*', 'itemref')]
const cfis = CFI.fromElements(itemrefs)

let seed = 12345
const rand = n => { seed = (seed * 1103515245 + 12345) % 2147483648; return seed % n }

const sections = []
for (const [i, ref] of itemrefs.entries()) {
  const item = items.get(ref.getAttribute('idref'))
  if (!item) continue
  const file = resolve(opfPath, item.getAttribute('href'))
  const type = item.getAttribute('media-type')
  const entry = { index: i, cfi: cfis[i], file, samples: [], ok: true }
  sections.push(entry)
  if (!/xhtml|html/.test(type)) { entry.ok = false; entry.why = type; continue }
  let doc
  // A browser knows the XHTML DTD's named entities in such a book; jsdom's XML parser does not.
  const named = name => { const t = window.document.createElement('textarea'); t.innerHTML = `&${name};`; return t.value }
  const source = read(file).replace(/&([a-zA-Z][a-zA-Z0-9]*);/g, (m, name) =>
    ['amp', 'lt', 'gt', 'quot', 'apos'].includes(name) ? m : (named(name) === `&${name};` ? m : `&#${named(name).codePointAt(0)};`))
  try { doc = parser.parseFromString(source, type === 'text/html' ? 'text/html' : 'application/xhtml+xml') }
  catch (e) { entry.ok = false; entry.why = String(e); continue }
  if (doc.getElementsByTagName('parsererror').length) { entry.ok = false; entry.why = 'parsererror'; continue }
  const walker = doc.createTreeWalker(doc.documentElement, 4 | 8) // text, CDATA
  const nodes = []
  let total = 0
  for (let n = walker.nextNode(); n; n = walker.nextNode()) { nodes.push({ n, at: total }); total += n.nodeValue.length }
  entry.textLength = total
  const body = doc.getElementsByTagName('body')[0]
  const inBody = nodes.filter(x => body && body.contains(x.n) && x.n.nodeValue.length > 0)
  if (!inBody.length) continue
  const want = Number(perSection)
  for (let k = 0; k < want; k++) {
    const x = inBody[rand(inBody.length)]
    const off = k % 5 === 0 ? 0 : rand(x.n.nodeValue.length)
    const range = doc.createRange()
    range.setStart(x.n, off)
    range.collapse(true)
    const local = CFI.fromRange(range)
    const cfi = CFI.joinIndir(cfis[i], local)
    // foliate reads it back to the same place
    const parts = CFI.parse(cfi); parts.shift()
    const back = CFI.toRange(doc, parts)
    const backAt = nodes.find(y => y.n === back?.startContainer)
    entry.samples.push({ g: x.at + off, cfi, back: backAt ? backAt.at + back.startOffset : -1 })
  }
}
fs.writeFileSync(out, JSON.stringify({ opf: opfPath, sections }, null, 0))
const n = sections.reduce((a, s) => a + s.samples.length, 0)
const bad = sections.reduce((a, s) => a + s.samples.filter(x => x.back !== x.g).length, 0)
console.log(`${path.basename(dir)}: ${sections.length} sections, ${sections.filter(s => !s.ok).length} not parsed, ${n} samples, foliate round-trip misses ${bad}`)
