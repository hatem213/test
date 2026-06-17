# Report Tool Agent Guide

This repository is a small offline browser application for turning ticket exports
into KPI and chart reports. The main application logic lives in
`ticket-report.html`; `serve.js` is only a static file server for local use.

## Mission

Use this repository to:

- understand how uploaded HubSpot or Ivanti exports are parsed
- safely modify report logic, filters, KPIs, and charts
- add new features without breaking the offline, single-file design

## Project Shape

- `ticket-report.html`
  Contains the full UI, styles, data parsing, report computation, rendering,
  and download logic.
- `serve.js`
  Minimal Node HTTP server that serves the app locally at
  `http://127.0.0.1:8000/ticket-report.html`.
- `vendor/`
  Bundled client-side libraries. Do not replace these casually.

## Working Rules

- Keep the app offline-first. Do not add network dependencies or remote CDN
  assets unless explicitly requested.
- Preserve the single-file architecture unless the user asks for a refactor.
- Prefer extending existing helpers and render flow over introducing a new
  framework or build step.
- Maintain support for both HubSpot-like and Ivanti-like exports.
- Be careful with large files. Existing code is optimized to avoid repeated
  expensive parsing.

## Core Data Flow

1. User uploads `.xlsx`, `.xls`, or `.csv`.
2. `parseWorkbook()` reads the file.
3. `detectColumns()` maps real headers to logical fields.
4. `prepRows()` caches normalized values under `row._`.
5. `populateFilters()` fills the filter UI from parsed data.
6. `computeReport()` applies filters and computes aggregates.
7. `renderReport()` updates KPIs and charts.
8. `downloadReportImage()` exports the visible report as PNG.

## Important App Conventions

- Parsed source rows are stored in `RAW_ROWS`.
- Header names are stored in `HEADERS`.
- Detected logical columns are stored in `COLS`.
- Precomputed row data is stored in `row._`; extend this when adding
  frequently-used derived values.
- Chart instances are stored in `charts` and must be destroyed before
  re-rendering.

## Safe Feature Patterns

- New filter:
  Add the UI control, populate it from parsed rows if needed, then apply it in
  `computeReport()`.
- New KPI:
  Compute it during the main aggregation pass in `computeReport()`, then render
  it in the KPI section.
- New chart:
  Add a canvas in the report markup, create/destroy the chart alongside the
  existing `charts` entries, and keep sizing responsive.
- New source column support:
  Extend `detectColumns()` using `findCol()` and consume the value through
  cached fields in `prepRows()`.

## Guardrails

- Do not recompute expensive date parsing inside filter loops if the value can
  be cached once in `prepRows()`.
- Do not break `parseXlsxFast()` fallback behavior. If fast parsing fails, the
  SheetJS fallback must still work.
- Do not assume every export contains every column.
- Do not surface deactivated or deleted users in user-based charts unless the
  user explicitly asks for that behavior.

## Change Checklist

- Does the feature still work with a CSV input?
- Does it still work when some expected columns are missing?
- Does re-rendering destroy and recreate affected charts safely?
- Does the change preserve offline operation?

For deeper implementation details, read `.agents/report-tool-agent.md`.
