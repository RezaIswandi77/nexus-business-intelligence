export function formatMoney(value: number, currency: string) {
  try {
    return new Intl.NumberFormat("id-ID", { style: "currency", currency, maximumFractionDigits: 0 }).format(value);
  } catch {
    return `${currency} ${value.toLocaleString("id-ID")}`;
  }
}

export function formatDate(value: string | null) {
  if (!value) return "No deadline";
  return new Date(`${value.slice(0, 10)}T00:00:00`).toLocaleDateString("id-ID", {
    day: "numeric",
    month: "short",
    year: "numeric",
  });
}

export function label(value: string) {
  return value.replaceAll("_", " ").replace(/\b\w/g, (letter) => letter.toUpperCase());
}

export function memberRoleLabel(value: string) {
  if (value === "manager") return "Project manager";
  if (value === "sales") return "Team member";
  return label(value);
}

export function getErrorMessage(error: unknown) {
  const details = error && typeof error === "object"
    ? error as { code?: unknown; message?: unknown }
    : {};
  const code = typeof details.code === "string" ? details.code : "";
  const message = error instanceof Error
    ? error.message.toLowerCase()
    : typeof details.message === "string"
      ? details.message.toLowerCase()
      : "";

  if (code === "42501" || message.includes("row-level security") || message.includes("permission denied")) {
    return "You do not have permission to perform this action.";
  }
  if (code === "23503") {
    return "A related client, project, or team member is no longer available. Refresh and try again.";
  }
  if (code === "23514" || code === "22P02") {
    return "Some information is invalid. Check the fields and try again.";
  }
  if (code === "PGRST116") {
    return "This record is no longer available. Refresh the page and try again.";
  }
  if (message.includes("fetch") || message.includes("network")) {
    return "Connection problem. Check your internet connection and try again.";
  }
  return "We could not complete that action. Please try again.";
}
