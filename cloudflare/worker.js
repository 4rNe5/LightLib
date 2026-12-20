// Cloudflare Workers runs this for what is not a file of the site
// (wrangler.jsonc: the files in dist are served without it): /sb/* is
// passed on to the sync project, /files/v1/* are the owner's book files
// in R2 (files.js), anything else is not here.
import { relay, prefix } from './relay.js'
import { files, prefix as filesPrefix } from './files.js'

export default {
  fetch(request, env) {
    const { pathname } = new URL(request.url)
    const upstream = env.SUPABASE_URL ? { upstream: env.SUPABASE_URL } : {}
    if (pathname.startsWith(prefix + '/')) return relay(request, upstream)
    if (pathname.startsWith(filesPrefix + '/')) return files(request, env, upstream)
    return env.ASSETS.fetch(request)
  },
}
