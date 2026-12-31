import { readFileSync, writeFileSync } from 'node:fs'
import { createElement } from 'react'
import { renderToString } from 'react-dom/server'
import { App } from '../dist/prerender/App.js'

const index = new URL('../dist/client/index.html', import.meta.url)
const template = readFileSync(index, 'utf8')
const root = '<div id="root"></div>'
if (!template.includes(root)) throw new Error('Missing empty React root in built HTML')

const markup = renderToString(createElement(App))
writeFileSync(index, template.replace(root, () => `<div id="root">${markup}</div>`))
