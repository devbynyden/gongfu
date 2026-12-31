import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import test from 'node:test'

test('built page includes the installation guide and three direct release links without scripts', () => {
  const html = readFileSync(new URL('../dist/client/index.html', import.meta.url), 'utf8')
    .replace(/<script\b[^>]*>[\s\S]*?<\/script>/gi, '')
  assert.match(html, /<h1>[^<]+<\/h1>/)
  assert.match(html, /<section id="install"[^>]*>[^]*?<ol>[^]*?Gongfu.app/)
  const downloads = [...html.matchAll(/<a\b[^>]* href="([^"]+\.zip)"/g)].map(match => match[1])
  assert.equal(downloads.length, 3)
  assert.equal(new Set(downloads).size, 1)
  assert.match(downloads[0], /^https:\/\/github\.com\/devbynyden\/gongfu\/releases\/download\/v[\d.]+\/Gongfu-[\d.]+-macOS-universal\.zip$/)
})
