import type { Database } from "@/types/database";

export type Project = Database["public"]["Tables"]["projects"]["Row"];
export type Task = Database["public"]["Tables"]["tasks"]["Row"];
export type Milestone = Database["public"]["Tables"]["project_milestones"]["Row"];
export type TaskComment = Database["public"]["Tables"]["task_comments"]["Row"];
export type Customer = Pick<Database["public"]["Tables"]["customers"]["Row"], "id" | "name" | "company">;
export type Member = { user_id: string; role: string; full_name: string | null };

export type ProjectStatus = "planning" | "active" | "on_hold" | "completed" | "cancelled";
export type TaskStatus = "backlog" | "todo" | "in_progress" | "review" | "blocked" | "done";
export type MilestoneStatus = "pending" | "in_progress" | "completed" | "cancelled";

export type ProjectWorkspaceData = {
  currentUserId: string | null;
  projects: Project[];
  customers: Customer[];
  members: Member[];
  tasks: Task[];
};

export type ProjectDetailsData = {
  tasks: Task[];
  milestones: Milestone[];
  comments: TaskComment[];
};

export type CreateProjectInput = {
  organization_id: string;
  customer_id: string;
  name: string;
  description: string | null;
  project_type: string;
  due_date: string | null;
  budget: number;
  currency: string;
  project_manager_id: string | null;
};

export type CreateTaskInput = {
  organization_id: string;
  project_id: string;
  title: string;
  priority: string;
  assignee_id: string | null;
  due_at: string | null;
};

export type CreateMilestoneInput = {
  organization_id: string;
  project_id: string;
  title: string;
};

export type CreateTaskCommentInput = {
  organization_id: string;
  project_id: string;
  task_id: string;
  body: string;
};
