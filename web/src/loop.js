// SPDX-License-Identifier: AGPL-3.0-only
// The demo loop is an animated AVIF (WebP as fallback) inside <picture>: it plays by itself,
// like a GIF. iPhone and iPad get the same loop as a muted MP4 instead. With
// prefers-reduced-motion only the still poster is shown (the <picture> sources are
// gated by that media query, and the video is never started).
export function initLoop(pic, video, reduced) {
  const ios = /iPad|iPhone|iPod/.test(navigator.userAgent) ||
    (navigator.platform === 'MacIntel' && navigator.maxTouchPoints > 1)
  if (!ios || reduced) return
  pic.hidden = true
  video.hidden = false
  const io = new IntersectionObserver((entries) => {
    for (const e of entries) {
      if (e.isIntersecting) { video.preload = 'auto'; video.play().catch(() => {}) }
      else video.pause()
    }
  }, { rootMargin: '200px' })
  io.observe(video)
}
