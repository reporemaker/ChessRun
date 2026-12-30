import { describe, expect, it } from 'vitest'
import www from './www'

const go = (url: string, method = 'GET') => www.fetch(new Request(url, { method }))

describe('www yönlendirmesi', () => {
  it('yolu ve sorguyu koruyarak asıl adrese kalıcı yönlendirir', () => {
    const res = go('https://www.chessrun.app/play/trio?x=1&y=a%20b')
    expect(res.status).toBe(301)
    expect(res.headers.get('location')).toBe('https://chessrun.app/play/trio?x=1&y=a%20b')
  })

  it('http isteğini de doğrudan https adresine gönderir', () => {
    expect(go('http://www.chessrun.app/about').headers.get('location')).toBe('https://chessrun.app/about')
  })

  it('yol başka bir siteye çıkamaz', () => {
    for (const p of ['//evil.example/a', '/\\evil.example', '/%2F%2Fevil.example', '/@evil.example']) {
      const to = new URL(go(`https://www.chessrun.app${p}`).headers.get('location')!)
      expect(to.origin).toBe('https://chessrun.app')
    }
  })

  it('HSTS başlığını taşır', () => {
    expect(go('https://www.chessrun.app/').headers.get('strict-transport-security')).toContain('max-age=31536000')
  })
})
