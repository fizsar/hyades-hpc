// Graba el panel de Grafana de Hyades (kiosk, 1280x800) con Playwright + Microsoft Edge.
import { chromium } from 'playwright-core'
import fs from 'node:fs'

const URL = 'http://localhost:3000/d/hyades/hyades?kiosk&from=now-4m&to=now&refresh=5s'
const SECONDS = Number(process.argv[2] || 14)
fs.rmSync('out', { recursive: true, force: true })

const browser = await chromium.launch({ channel: 'msedge', headless: true })
const ctx = await browser.newContext({
  viewport: { width: 1280, height: 800 },
  deviceScaleFactor: 1,
  recordVideo: { dir: 'out', size: { width: 1280, height: 800 } },
})
const t0 = Date.now()
const page = await ctx.newPage()
await page.goto(URL, { waitUntil: 'networkidle' })
// espera a que los paneles tengan datos pintados
await page.waitForSelector('canvas, svg', { timeout: 20000 })
await page.waitForTimeout(2500)
const readyAt = (Date.now() - t0) / 1000
console.log('LISTO_EN', readyAt.toFixed(2))
await page.waitForTimeout(SECONDS * 1000)
await ctx.close()
await browser.close()
console.log('FICHEROS', fs.readdirSync('out').join(','))
