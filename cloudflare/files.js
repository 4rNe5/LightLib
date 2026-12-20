// The owner's book files, kept in Cloudflare R2 (the bucket bound as
// BOOKS in wrangler.jsonc) and not in the sync project's storage, which
// is 1 GB for the whole organisation. The project keeps everything else
// (the rows, the small covers, who may sign in).
//
//   GET|HEAD /files/v1/<user id>/<md5>.<format>        the file, or a Range of it
//   PUT      /files/v1/<user id>/<md5>.<format>        a file (its MD5 must be <md5>)
//   DELETE   /files/v1/<user id>/<md5>.<format>        gone, here and in the project
//   POST     /files/v1/<user id>/<md5>.<format>?move   the project's copy brought here
//
// Who asks is the project's business: the request carries the project's
// key and the caller's session token, and the project answers file_user()
// with the caller's id when the caller is an owner (no secret here). A
// file the project still holds and R2 does not is copied over when it is
// first read; "move" also deletes the project's copy once R2 holds the
// same bytes (R2 checks the MD5 the name gives).

import { project } from './relay.js'

export const prefix = '/files/v1'
const name = /^([0-9a-f-]{36})\/([0-9a-f]{32})\.([a-z0-9]{1,8})$/
const cors = {
  'access-control-allow-origin': '*',
  'access-control-allow-methods': 'GET, HEAD, PUT, DELETE, POST, OPTIONS',
  'access-control-allow-headers': 'authorization, apikey, range, content-type, x-client-info',
  'access-control-expose-headers': 'content-length, content-range, accept-ranges, etag',
  'access-control-max-age': '86400',
}
const types = { epub: 'application/epub+zip', pdf: 'application/pdf' }

/** Answers of file_user() by token, kept a few minutes (bounded). */
const owners = new Map()

/** [body]: a plain object is sent as JSON, a stream as it is. */
function answer(status, body, headers = {}) {
  const json = body !== null && body !== undefined && Object.getPrototypeOf(body) === Object.prototype
  return new Response(json ? JSON.stringify(body) : body ?? null, {
    status,
    headers: { ...cors, 'cache-control': 'no-store', ...(json ? { 'content-type': 'application/json' } : {}), ...headers },
  })
}

/** The token's expiry (seconds), read without checking it: the project checked it. */
function expiry(token) {
  try {
    const part = token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/')
    return JSON.parse(atob(part)).exp ?? 0
  } catch {
    return 0
  }
}

/** The caller's id when the project says the caller is an owner, else null. */
async function caller(request, upstream, send) {
  const auth = request.headers.get('authorization') ?? ''
  const key = request.headers.get('apikey')
  if (!auth.startsWith('Bearer ') || !key) return null
  const now = Date.now() / 1000
  const known = owners.get(auth)
  if (known && known.until > now) return known.uid
  const res = await send(`${upstream}/rest/v1/rpc/file_user`, {
    method: 'POST',
    headers: { authorization: auth, apikey: key, 'content-type': 'application/json' },
    body: '{}',
  })
  if (!res.ok) return null
  const uid = await res.json().catch(() => null)
  if (typeof uid !== 'string') return null
  if (owners.size > 200) owners.clear()
  owners.set(auth, { uid, until: Math.min(expiry(auth.slice(7)), now + 300) })
  return uid
}

/** bytes=a-b or bytes=a- as R2's range; null when there is none or another kind. */
function rangeOf(header) {
  const m = /^bytes=(\d+)-(\d*)$/.exec(header ?? '')
  if (!m) return null
  const offset = Number(m[1])
  if (m[2] === '') return { offset }
  const end = Number(m[2])
  return end < offset ? null : { offset, length: end - offset + 1 }
}

/** What the project's storage has at [key]: its answer (the caller's own token). */
function fromProject(request, key, upstream, send, method = 'GET') {
  return send(`${upstream}/storage/v1/object/books/${key}`, {
    method,
    headers: { authorization: request.headers.get('authorization'), apikey: request.headers.get('apikey') },
  })
}

/** The project's copy put into R2 (checked against [md5]); true when R2 has it now. */
async function copyIn(bucket, request, key, md5, type, upstream, send) {
  const res = await fromProject(request, key, upstream, send)
  if (!res.ok) return false
  // Passed on as it comes, not gathered first: gathered into one buffer,
  // the largest book (40 MB) was never moved while every other one was
  // (the free plan's CPU time or memory; the Worker's log not read).
  const length = Number(res.headers.get('content-length'))
  let body
  if (length > 0 && res.body && typeof FixedLengthStream === 'function') {
    const { readable, writable } = new FixedLengthStream(length)
    res.body.pipeTo(writable).catch(() => {})
    body = readable
  } else {
    body = await res.arrayBuffer()
  }
  await bucket.put(key, body, { md5, httpMetadata: { contentType: type } })
  return true
}

/** The answer to a request under /files/v1/ ([env].BOOKS the bucket). */
export async function files(request, env, { upstream = project, send = fetch } = {}) {
  if (request.method === 'OPTIONS') return answer(204)
  const url = new URL(request.url)
  const m = name.exec(url.pathname.slice(prefix.length + 1))
  if (!url.pathname.startsWith(prefix + '/') || !m) return answer(404, { error: 'not found' })
  const [key, owner, md5, format] = m
  const bucket = env.BOOKS
  if (!bucket) return answer(503, { error: 'no bucket' })
  const uid = await caller(request, upstream, send)
  if (!uid) return answer(401, { error: 'not an owner' })
  if (uid !== owner) return answer(403, { error: 'not yours' })
  const type = types[format] ?? 'application/octet-stream'

  try {
    switch (request.method) {
      case 'GET':
      case 'HEAD': {
        const range = rangeOf(request.headers.get('range'))
        const read = () =>
          request.method === 'HEAD' ? bucket.head(key) : bucket.get(key, range ? { range } : {})
        let object = await read()
        if (!object && (await copyIn(bucket, request, key, md5, type, upstream, send))) object = await read()
        if (!object) return answer(404, { error: 'not found' })
        const headers = {
          'content-type': object.httpMetadata?.contentType ?? type,
          'accept-ranges': 'bytes',
          etag: object.httpEtag,
        }
        if (range && request.method === 'GET') {
          const start = range.offset
          if (start >= object.size) return answer(416, null, { 'content-range': `bytes */${object.size}` })
          const end = Math.min(object.size, start + (range.length ?? object.size)) - 1
          return answer(206, object.body, {
            ...headers,
            'content-length': String(end - start + 1),
            'content-range': `bytes ${start}-${end}/${object.size}`,
          })
        }
        return answer(200, request.method === 'HEAD' ? null : object.body, {
          ...headers,
          'content-length': String(object.size),
        })
      }
      case 'PUT': {
        if (!request.headers.get('content-length')) return answer(411, { error: 'length required' })
        await bucket.put(key, request.body, { md5, httpMetadata: { contentType: type } })
        return answer(200, { key })
      }
      case 'DELETE': {
        await bucket.delete(key)
        await fromProject(request, key, upstream, send, 'DELETE').catch(() => null)
        return answer(200, { key })
      }
      case 'POST': {
        if (!url.searchParams.has('move')) return answer(405, { error: 'method' })
        let object = await bucket.head(key)
        if (!object && !(await copyIn(bucket, request, key, md5, type, upstream, send))) {
          return answer(404, { error: 'not found' })
        }
        object ??= await bucket.head(key)
        // Only bytes R2 holds under the MD5 they were checked against leave the project.
        if (object?.checksums?.md5 && hex(object.checksums.md5) !== md5) {
          return answer(409, { error: 'md5 differs', key })
        }
        const gone = await fromProject(request, key, upstream, send, 'DELETE')
        return answer(200, { key, size: object?.size ?? null, removed: gone.ok })
      }
      default:
        return answer(405, { error: 'method' })
    }
  } catch (e) {
    const message = String(e?.message ?? e)
    // A part past the end of the file.
    if (request.headers.get('range') && /range/i.test(message)) return answer(416, { error: message })
    // R2 refuses bytes whose MD5 is not the one given (a damaged upload).
    return answer(/md5|checksum|digest/i.test(message) ? 400 : 500, { error: message })
  }
}

function hex(buffer) {
  return [...new Uint8Array(buffer)].map(b => b.toString(16).padStart(2, '0')).join('')
}

/** For tests: forget who was asked about. */
export function forgetOwners() {
  owners.clear()
}
