/** www.chessrun.app → chessrun.app. Ayrı Worker: bkz. server/www/wrangler.toml */
export default {
  fetch(request: Request): Response {
    const to = new URL(request.url)
    to.protocol = 'https:'
    to.host = 'chessrun.app'
    return new Response(null, {
      status: 301,
      headers: {
        Location: to.href,
        'Cache-Control': 'public, max-age=3600',
        'Strict-Transport-Security': 'max-age=31536000; includeSubDomains',
      },
    })
  },
}
