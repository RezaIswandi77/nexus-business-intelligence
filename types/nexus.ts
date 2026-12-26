export type Lead = {
  id: string;
  name: string;
  company: string | null;
  email: string | null;
  estimated_value: number | string;
  status: string;
  created_at: string;
};

export type Deal = {
  id: string;
  title: string;
  value: number | string;
  stage: string;
  probability: number;
};

export type Customer = {
  id: string;
  name: string;
  email: string | null;
  phone: string | null;
  company: string | null;
  status: "active" | "inactive" | "prospect";
  notes: string | null;
  created_at: string;
};

export type TeamMember = {
  id: string;
  membership_id: string;
  full_name: string | null;
  avatar_url: string | null;
  role: string;
  joined_at: string;
  is_current_user: boolean;
};

export type AuditLog = {
  id: number;
  action: string;
  entity_type: string;
  entity_id: string | null;
  created_at: string;
};

export type ActivityItem = {
  id: string;
  type: string;
  title: string;
  description: string | null;
  due_at: string | null;
  completed_at: string | null;
  created_at: string;
};

export type SalesTarget = {
  id: string;
  target_amount: number | string;
  period_start: string;
  period_end: string;
};

export type Membership = {
  organization_id: string;
  role: string;
  created_at: string;
  organizations: { id: string; name: string; slug: string } | null;
};

export type View =
  | "Overview"
  | "Leads"
  | "Pipeline"
  | "Customers"
  | "Projects"
  | "Analytics"
  | "Tasks"
  | "Team"
  | "Activity"
  | "Settings";
