import type { PostgrestResponse } from "@supabase/supabase-js";

const DEFAULT_PAGE_SIZE = 500;

export async function fetchAllPages<T>(
  fetchPage: (from: number, to: number) => PromiseLike<PostgrestResponse<T>>,
  pageSize = DEFAULT_PAGE_SIZE,
): Promise<T[]> {
  if (!Number.isSafeInteger(pageSize) || pageSize < 1) {
    throw new RangeError("Page size must be a positive safe integer.");
  }

  const rows: T[] = [];
  for (let from = 0; ; from += pageSize) {
    const { data, error } = await fetchPage(from, from + pageSize - 1);
    if (error) throw error;
    const page = data ?? [];
    rows.push(...page);
    if (page.length < pageSize) return rows;
  }
}
