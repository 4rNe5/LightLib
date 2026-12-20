// The book files in R2: an owner reads, writes and deletes their own;
// nobody else does; the project's copy is brought over when read, and
// "move" leaves the project only once R2 holds the same bytes.
import { test, beforeEach } from 'node:test'
import assert from 'node:assert/strict'
import { createHash } from 'node:crypto'
import { files, forgetOwners } from '../files.js'

const site = 'https://lightlib.4rnne5.workers.dev'
const upstream = 'https://project.test'
const uid = '00000000-0000-4000-8000-000000000001'
const other = '00000000-0000-4000-8000-000000000002'
const book = Buffer.from(Array.from({ length: 5000 }, (_, i) => (i * 7) % 251))
const md5 = createHash('md5').update(book).digest('hex')
const key = `${uid}/${md5}.epub`
const exp = Math.floor(Date.now() / 1000) + 3600
const b64 = o => Buffer.from(JSON.stringify(o)).toString('base64url')
const token = `${b64({ alg: 'ES256' })}.${b64({ sub: uid, exp })}.sig`
const signed = { apikey: 'sb_publishable_k', authorization: `Bearer ${token}` }

/** A stand-in for R2: MD5 checked as R2 does, ranges, what was done. */
class Bucket {
  constructor() { this.objects = new Map(); this.done = [] }
  async put(k, value, { md5: want } = {}) {
    const bytes = Buffer.from(value instanceof ArrayBuffer ? new Uint8Array(value) : await new Response(value).arrayBuffer())
    const got = createHash('md5').update(bytes).digest()
    if (want && got.toString('hex') !== want) throw new Error('put: The Content-MD5 you specified did not match what we received.')
    this.objects.set(k, bytes); this.done.push(`put ${k}`)
    return this.meta(k)
  }
  meta(k) {
    const bytes = this.objects.get(k)
    return { key: k, size: bytes.length, httpEtag: '"e"', httpMetadata: { contentType: 'application/epub+zip' }, checksums: { md5: createHash('md5').update(bytes).digest().buffer } }
  }
  async head(k) { return this.objects.has(k) ? this.meta(k) : null }
  async get(k, { range } = {}) {
    const bytes = this.objects.get(k)
    if (!bytes) return null
    if (range && range.offset >= bytes.length) throw new Error('get: The requested range is not satisfiable')
    const part = range ? bytes.subarray(range.offset, range.length ? range.offset + range.length : undefined) : bytes
    return { ...this.meta(k), body: new Response(part).body }
  }
  async delete(k) { this.objects.delete(k); this.done.push(`delete ${k}`) }
}

/** A stand-in for the project: file_user() and the storage's copies. */
function project({ owner = uid, stored = {} } = {}) {
  const asked = []
  const send = async (url, init) => {
    asked.push(`${init.method} ${url.slice(upstream.length)}`)
    const auth = new Headers(init.headers).get('authorization')
    if (url.endsWith('/rest/v1/rpc/file_user')) {
      return new Response(JSON.stringify(auth === `Bearer ${token}` ? owner : null), { headers: { 'content-type': 'application/json' } })
    }
    const m = /\/storage\/v1\/object\/books\/(.+)$/.exec(url)
    if (m) {
      const bytes = stored[m[1]]
      if (!bytes) return new Response('{"error":"not_found"}', { status: 400 })
      if (init.method === 'DELETE') { delete stored[m[1]]; return new Response('{}') }
      return new Response(bytes, { headers: { 'content-length': String(bytes.length) } })
    }
    return new Response('?', { status: 404 })
  }
  return { asked, send, stored }
}

const call = (path, env, p, init = {}) =>
  files(new Request(site + path, { ...init, headers: { ...signed, ...(init.headers ?? {}) } }), env, { upstream, send: p.send })

beforeEach(() => forgetOwners())

test('a book put by its owner is read back whole and in parts', async () => {
  const env = { BOOKS: new Bucket() }, p = project()
  const put = await call(`/files/v1/${key}`, env, p, { method: 'PUT', body: book, headers: { 'content-length': String(book.length) }, duplex: 'half' })
  assert.equal(put.status, 200)
  const whole = await call(`/files/v1/${key}`, env, p)
  assert.equal(whole.status, 200)
  assert.equal(whole.headers.get('content-length'), String(book.length))
  assert.equal(whole.headers.get('access-control-allow-origin'), '*')
  assert.deepEqual(Buffer.from(await whole.arrayBuffer()), book)
  const part = await call(`/files/v1/${key}`, env, p, { headers: { range: 'bytes=100-139' } })
  assert.equal(part.status, 206)
  assert.equal(part.headers.get('content-range'), `bytes 100-139/${book.length}`)
  assert.deepEqual(Buffer.from(await part.arrayBuffer()), book.subarray(100, 140))
  const tail = await call(`/files/v1/${key}`, env, p, { headers: { range: `bytes=${book.length - 10}-` } })
  assert.equal(tail.headers.get('content-range'), `bytes ${book.length - 10}-${book.length - 1}/${book.length}`)
  const past = await call(`/files/v1/${key}`, env, p, { headers: { range: `bytes=${book.length}-${book.length + 9}` } })
  assert.equal(past.status, 416)
  // The project was asked who this is once, not for every request.
  assert.equal(p.asked.filter(a => a.endsWith('file_user')).length, 1)
})

test('bytes that are not the book its name says are refused', async () => {
  const env = { BOOKS: new Bucket() }, p = project()
  const bad = Buffer.from(book); bad[10] ^= 1
  const put = await call(`/files/v1/${key}`, env, p, { method: 'PUT', body: bad, headers: { 'content-length': String(bad.length) }, duplex: 'half' })
  assert.equal(put.status, 400)
  assert.equal(env.BOOKS.objects.size, 0)
})

test('no token, a stranger, another owner\'s folder: nothing is done', async () => {
  const env = { BOOKS: new Bucket() }
  env.BOOKS.objects.set(key, book)
  const bare = await files(new Request(`${site}/files/v1/${key}`), env, { upstream, send: project().send })
  assert.equal(bare.status, 401)
  const stranger = await call(`/files/v1/${key}`, env, project({ owner: null }))
  assert.equal(stranger.status, 401)
  forgetOwners()
  const theirs = await call(`/files/v1/${other}/${md5}.epub`, env, project())
  assert.equal(theirs.status, 403)
  const cover = await call(`/files/v1/${uid}/${md5}.cover.jpg`, env, project())
  assert.equal(cover.status, 404)
  // (The URL is read with its dots resolved: another owner's folder.)
  const traversal = await call(`/files/v1/${uid}/../${other}/${md5}.epub`, env, project())
  assert.equal(traversal.status, 403)
})

test('a book only the project has is brought over when it is read', async () => {
  const env = { BOOKS: new Bucket() }, p = project({ stored: { [key]: book } })
  const part = await call(`/files/v1/${key}`, env, p, { headers: { range: 'bytes=0-99' } })
  assert.equal(part.status, 206)
  assert.deepEqual(Buffer.from(await part.arrayBuffer()), book.subarray(0, 100))
  assert.ok(env.BOOKS.objects.has(key))
  // Read only: the project keeps its copy until it is moved.
  assert.ok(p.stored[key])
})

test('move: copied, checked, and only then gone from the project', async () => {
  const env = { BOOKS: new Bucket() }, p = project({ stored: { [key]: book } })
  const moved = await call(`/files/v1/${key}?move`, env, p, { method: 'POST' })
  assert.equal(moved.status, 200)
  assert.deepEqual(await moved.json(), { key, size: book.length, removed: true })
  assert.deepEqual(env.BOOKS.objects.get(key), book)
  assert.equal(p.stored[key], undefined)
  // Again: R2 has it, nothing left to remove.
  const again = await call(`/files/v1/${key}?move`, env, p, { method: 'POST' })
  assert.equal(again.status, 200)
  assert.equal((await again.json()).removed, false)
})

test('move: a project copy whose bytes are not its name stays where it is', async () => {
  const bad = Buffer.from(book); bad[0] ^= 1
  const env = { BOOKS: new Bucket() }, p = project({ stored: { [key]: bad } })
  const moved = await call(`/files/v1/${key}?move`, env, p, { method: 'POST' })
  assert.equal(moved.status, 400)
  assert.ok(p.stored[key])
  assert.equal(env.BOOKS.objects.size, 0)
})

test('delete: gone from R2 and from the project', async () => {
  const env = { BOOKS: new Bucket() }, p = project({ stored: { [key]: book } })
  env.BOOKS.objects.set(key, book)
  const res = await call(`/files/v1/${key}`, env, p, { method: 'DELETE' })
  assert.equal(res.status, 200)
  assert.equal(env.BOOKS.objects.size, 0)
  assert.equal(p.stored[key], undefined)
  const missing = await call(`/files/v1/${key}`, env, p)
  assert.equal(missing.status, 404)
})

test('a browser\'s preflight is answered without asking anyone', async () => {
  const p = project()
  const res = await files(new Request(`${site}/files/v1/${key}`, { method: 'OPTIONS' }), { BOOKS: new Bucket() }, { upstream, send: p.send })
  assert.equal(res.status, 204)
  assert.match(res.headers.get('access-control-allow-headers'), /authorization/)
  assert.match(res.headers.get('access-control-expose-headers'), /content-range/)
  assert.equal(p.asked.length, 0)
})
