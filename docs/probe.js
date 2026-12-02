/**
 * In-page probe for UI Studio. Paste the whole file into DevTools → Console
 * (or run `uiProbe()` after pasting) and send back the printed report.
 *
 * It only reads: document attributes, the token layer's computed values, the
 * injected stylesheet and the geometry of the main surfaces.
 */
(() => {
  const root = document.getElementById('root')
  const body = document.body
  const styles = [...document.querySelectorAll('style[id]')].map((node) => ({
    id: node.id,
    kb: Math.round(node.textContent.length / 1024),
  }))
  const varOf = (name) => getComputedStyle(body).getPropertyValue(name).trim()
  const frame = root && root.querySelector('div[class*="frame"]')
  const sidebar = root && root.querySelector('div[class*="sidebarCol"]')
  const center = root && root.querySelector('div[class*="centerCol"]')
  const top = (el) => (el === null ? null : getComputedStyle(el).backgroundColor)
  const report = {
    dark: body.hasAttribute('data-ds-dark-theme'),
    markers: {
      studio: body.getAttribute('data-dshui-studio'),
      theme: body.getAttribute('data-dshui-theme'),
      wall: body.getAttribute('data-dshui-wall'),
      glass: body.getAttribute('data-dshui-glass'),
    },
    tokens: {
      bgBase: varOf('--dsw-alias-bg-base'),
      layer1: varOf('--dsw-alias-bg-layer-1'),
      labelPrimary: varOf('--dsw-alias-label-primary'),
      brand: varOf('--dsw-alias-brand-primary'),
      accent: varOf('--dsw-alias-brand-primary-new-colorprimary-new-color'),
      sidebar: varOf('--dsw-specific-sidebar-fill'),
      radiusMd: varOf('--dsw-radius-md'),
      fontText: varOf('--dsw-font-family').slice(0, 80),
    },
    painted: {
      frame: top(frame),
      sidebar: top(sidebar),
      center: top(center),
      html: getComputedStyle(document.documentElement).backgroundColor,
      htmlBefore: getComputedStyle(document.documentElement, '::before').backgroundImage.slice(0, 60),
      bodyAfterGrain: getComputedStyle(body, '::after').backgroundImage.slice(0, 40),
    },
    styles,
    sidebarEntries: [...document.querySelectorAll('nav button[aria-label]')].map((b) => b.getAttribute('aria-label')),
    studioStylesheet: (() => {
      const node = document.getElementById('dsh-ui-studio-sheet')
      return node === null ? 'MISSING' : node.textContent.length + ' chars'
    })(),
  }
  console.log(JSON.stringify(report, null, 2))
  return report
})()
