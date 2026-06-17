# Ticket Performance Report

A self-contained, offline tool that turns a HubSpot or Ivanti ticket export
(`.xlsx` / `.csv`) into a visual performance report (KPIs + charts). Everything
runs in the browser — uploaded files are never sent anywhere.

## What's in the folder

| File | Purpose |
|------|---------|
| `ticket-report.html` | The app itself (UI + all logic). |
| `serve.js` | Tiny local web server used to open the app. |
| `start.bat` | Double-click launcher (Windows). |
| `vendor/` | Bundled libraries (xlsx, fflate, chart.js, html2canvas) — no internet needed. |

## How to run

### Option A — Windows (easiest)

1. Make sure [Node.js](https://nodejs.org) is installed.
2. Double-click **`start.bat`**.
3. Your browser opens at `http://127.0.0.1:8000/ticket-report.html`.

### Option B — Any OS (terminal)

1. Install [Node.js](https://nodejs.org).
2. Open a terminal in this folder.
3. Run:

   ```bash
   node serve.js
   ```

4. Open `http://127.0.0.1:8000/ticket-report.html` in your browser.

To use a different port:

```bash
# Windows (PowerShell)
$env:PORT=9000; node serve.js

# macOS / Linux
PORT=9000 node serve.js
```

Stop the server with `Ctrl + C`.

> You can also just open `ticket-report.html` directly in a browser, but running
> through `serve.js` is recommended so the bundled libraries load reliably.

## How to use

1. **Upload** your tickets export (drag & drop, or "Choose file"). `.xlsx` and `.csv` are supported.
2. Adjust the **filters** (client, status, created date range, SLA weekend) as needed.
3. Click **Generate report** to refresh the charts.
4. Click **Download report image** to save the report as a PNG.

## Notes

- The tool auto-detects columns, so HubSpot and Ivanti exports both work without configuration.
- Deactivated/deleted accounts are excluded from the per-user charts.
- No data leaves your machine; all parsing and charting happen locally in the browser.
