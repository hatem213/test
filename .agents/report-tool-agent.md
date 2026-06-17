# Report Tool Code Map

This file gives an editing agent enough context to understand and extend the
application without first reverse engineering the whole HTML file.

## High-Level Summary

The app is a client-side reporting tool. It reads exported ticket data,
normalizes column names from different systems, computes summary metrics, and
renders charts with Chart.js. There is no backend.

## Runtime Structure

Everything below lives in `ticket-report.html`.

### UI sections

- uploader card
  Handles drag-and-drop, file pick, filters, status messages, and export action.
- report section
  Hidden until data is loaded and rendered. Holds title, summary, KPI cards,
  and chart canvases.

### Global state

- `RAW_ROWS`
  Original parsed rows, one object per row.
- `HEADERS`
  Raw header list from the uploaded sheet.
- `COLS`
  Logical column mapping such as status, customer, owner, created date, and
  closed date.
- `charts`
  Active Chart.js instances. Always destroy before recreating.
- `IS_IVANTI`
  Enables Ivanti-specific user filtering logic.

## Main Functions

### Parsing and normalization

- `excelSerialToDate(serial)`
  Converts Excel serials and other date-like values into `Date`.
- `parseXlsxFast(arrayBuffer)`
  Fast path for `.xlsx` using `fflate` and direct XML parsing.
- `parseWorkbook(arrayBuffer)`
  Uses fast parsing first, then falls back to SheetJS for CSV, `.xls`, or odd
  workbook shapes.
- `detectColumns()`
  Maps uploaded headers into logical columns using `findCol()`.
- `prepRows()`
  Precomputes row-level cached fields under `row._`. This is the preferred place
  to add derived fields used by filtering or charts.

### Filter setup

- `fillSelect(sel, values, allLabel)`
- `populateFilters()`

These read from `RAW_ROWS` and cached row data to build filter options.

### Report computation

- `computeReport()`

This is the main aggregation function. It:

- reads active filters from the DOM
- filters `RAW_ROWS`
- computes total tickets
- computes closed/resolved totals
- computes SLA breach totals
- builds category counts
- builds per-user closed counts
- builds average closing time per user

If you need a new metric, add it here during the same aggregation pass when
possible.

### Rendering

- `destroyCharts()`
- `drawHValueLabels(chart)`
- `drawVValueLabels(chart)`
- `renderReport()`

`renderReport()` owns all visible output. Keep UI text, KPIs, and chart setup in
sync with `computeReport()`.

### File and event flow

- `handleFile(file)`
- `downloadReportImage()`
- `DOMContentLoaded` listener

`handleFile()` is the entrypoint after upload. It parses, detects columns,
populates filters, and renders immediately.

## Source Compatibility

The app supports multiple export formats by detecting equivalent columns.

Current logical fields include:

- status
- category
- customer
- create
- close
- owner
- l2owner
- modified
- breached
- user

When adding new source support:

1. Extend `detectColumns()`.
2. Cache the normalized value in `prepRows()`.
3. Use the cached value in filtering or aggregation.

## Ivanti-Specific Behavior

Ivanti files are detected by headers such as:

- `Task ID`
- `OwnerTeam`
- `Parent_Category`
- `Is Breached`

For Ivanti uploads:

- per-user closed ticket charts are limited to a known support team
- matching uses keyword fragments rather than exact spelling

Be cautious when changing this logic because it affects who appears in user
charts.

## Performance Expectations

The code is already optimized for larger exports.

Preserve these patterns:

- parse dates once in `prepRows()`
- avoid repeated normalization inside render loops
- aggregate multiple metrics in one pass through filtered rows
- avoid day-by-day date walking unless necessary
- prefer extending existing cached structures over recomputing from raw cells

## Safe Editing Strategy

When adding a feature, use this order:

1. Add or update any needed UI elements.
2. Extend `detectColumns()` if the feature depends on new input columns.
3. Extend `prepRows()` with cached normalized fields.
4. Update `populateFilters()` if the user needs a new selectable filter.
5. Update `computeReport()` to produce the new aggregate.
6. Update `renderReport()` to display the result.
7. If the feature adds a chart, register and destroy it through `charts`.

## Things To Avoid

- adding external APIs or remote assets
- introducing a framework or bundler without a direct request
- breaking the fallback parser path
- assuming all rows contain valid create or close dates
- computing from raw row properties when a cached `row._` field should exist

## Validation Notes

After a change, validate:

- upload still works
- filters still reset correctly
- charts re-render without duplicates
- report export still downloads a PNG
- missing-column files degrade gracefully
