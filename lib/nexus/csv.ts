export type CsvCell = string | number | null | undefined;

/**
 * Serialize tabular data as RFC 4180-style CSV.
 * String values that could be interpreted as spreadsheet formulas are prefixed
 * with an apostrophe to reduce CSV formula-injection risk.
 */
export function serializeCsv(
  columns: readonly string[],
  rows: readonly (readonly CsvCell[])[],
): string {
  const escapeCell = (value: CsvCell): string => {
    const raw = String(value ?? "");
    const safe =
      typeof value === "string" && /^[\s]*[=+\-@]/.test(raw)
        ? `'${raw}`
        : raw;

    return `"${safe.replace(/"/g, '""')}"`;
  };

  return [
    columns.map(escapeCell).join(","),
    ...rows.map((row) => row.map(escapeCell).join(",")),
  ].join("\r\n");
}
