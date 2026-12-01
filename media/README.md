# How the demo loop was made

`web/public/media/hyades-demo.{avif,webp,mp4}` and the poster are a ~36 s loop of the real cluster:
a terminal part (asciinema → agg) and a Grafana part (Playwright), joined with cross-fades.
The scripts here are the ones that were used; they expect the tools under `~/hyades-media/tools/`.

| Step | Script | Tool (pinned) |
|---|---|---|
| Terminal: types the commands at human pace and runs them for real as `alice` | `driver.sh` (under `asciinema rec --headless --window-size 88x24`) | asciinema 3.2.1 |
| Cast → GIF, dark theme, JetBrains Mono 24 px, idle time capped at 1.6 s | `agg --font-dir … --idle-time-limit 1.6 --last-frame-duration 2.5` | agg 1.9.0, JetBrains Mono 2.304 |
| Real load for the dashboard (running and queued jobs) | `load.sh` | — |
| Grafana, kiosk, 1280x800 | `record.mjs` | playwright-core 1.65.2 + Microsoft Edge |
| Join with fades, export MP4 / AVIF / WebP / poster | `make-loop.sh`, `finalize.sh` | ffmpeg 7.0.2 (static), libavif 1.4.2 |

The jobs accept optional overrides so the recording stays short (defaults unchanged):
`PI_INTERVALS`, `MNIST_TRAIN` and `MNIST_EPOCHS`.
