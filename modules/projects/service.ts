import type { PostgrestResponse, SupabaseClient } from "@supabase/supabase-js";
import type { Database } from "@/types/database";
import type {
  CreateMilestoneInput,
  CreateProjectInput,
  CreateTaskCommentInput,
  CreateTaskInput,
  Milestone,
  MilestoneStatus,
  Project,
  ProjectDetailsData,
  ProjectStatus,
  ProjectWorkspaceData,
  Task,
  TaskStatus,
} from "./types";


type ProjectClient = SupabaseClient<Database>;

const PAGE_SIZE = 500;

async function fetchAllPages<T>(
  fetchPage: (from: number, to: number) => PromiseLike<PostgrestResponse<T>>,
): Promise<T[]> {
  const rows: T[] = [];
  for (let from = 0; ; from += PAGE_SIZE) {
    const { data, error } = await fetchPage(from, from + PAGE_SIZE - 1);
    if (error) throw error;
    const page = data ?? [];
    rows.push(...page);
    if (page.length < PAGE_SIZE) return rows;
  }
}

export async function getProjectWorkspaceData(
  supabase: ProjectClient,
  organizationId: string,
): Promise<ProjectWorkspaceData> {
  const [{ data: authData, error: authError }, projects, customers, memberRows, tasks] = await Promise.all([
    supabase.auth.getUser(),
    fetchAllPages((from, to) => supabase.from("projects").select("*").eq("organization_id", organizationId).order("created_at", { ascending: false }).range(from, to)),
    fetchAllPages((from, to) => supabase.from("customers").select("id,name,company").eq("organization_id", organizationId).order("name").range(from, to)),
    fetchAllPages((from, to) => supabase.from("memberships").select("user_id,role").eq("organization_id", organizationId).order("user_id").range(from, to)),
    fetchAllPages((from, to) => supabase.from("tasks").select("*").eq("organization_id", organizationId).order("created_at", { ascending: false }).range(from, to)),
  ]);

  if (authError) throw authError;

  const profileRows = memberRows.length
    ? await fetchAllPages((from, to) => supabase.from("profiles").select("id,full_name").in("id", memberRows.map((member) => member.user_id)).order("id").range(from, to))
    : [];
  const profileNames = new Map(profileRows.map((profile) => [profile.id, profile.full_name]));
  return {
    currentUserId: authData.user?.id ?? null,
    projects,
    customers,
    members: memberRows.map((member) => ({
      user_id: member.user_id,
      role: member.role,
      full_name: profileNames.get(member.user_id) ?? null,
    })),
    tasks,
  };
}

export async function getProjectDetails(
  supabase: ProjectClient,
  organizationId: string,
  projectId: string,
): Promise<ProjectDetailsData> {
  const [tasks, milestones, commentsNewestFirst] = await Promise.all([
    fetchAllPages((from, to) => supabase.from("tasks").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("created_at", { ascending: false }).range(from, to)),
    fetchAllPages((from, to) => supabase.from("project_milestones").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("due_date").range(from, to)),
    supabase.from("task_comments").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("created_at", { ascending: false }).limit(150).then(({ data, error }) => {
      if (error) throw error;
      return data ?? [];
    }),
  ]);
  return {
    tasks,
    milestones,
    comments: commentsNewestFirst.reverse(),
  };
}

export async function createProjectRecord(supabase: ProjectClient, input: CreateProjectInput): Promise<Project> {
  const { data, error } = await supabase.from("projects").insert(input).select("*").single();
  if (error) throw error;
  return data;
}

export async function createTaskRecord(supabase: ProjectClient, input: CreateTaskInput): Promise<Task> {
  const { data, error } = await supabase.from("tasks").insert(input).select("*").single();
  if (error) throw error;
  return data;
}

export async function createMilestoneRecord(supabase: ProjectClient, input: CreateMilestoneInput): Promise<Milestone> {
  const { data, error } = await supabase.from("project_milestones").insert(input).select("*").single();
  if (error) throw error;
  return data;
}

export async function updateProjectRecord(
  supabase: ProjectClient,
  organizationId: string,
  projectId: string,
  status: ProjectStatus,
): Promise<Project> {
  const { data, error } = await supabase.from("projects").update({ status }).eq("id", projectId).eq("organization_id", organizationId).select("*").single();
  if (error) throw error;
  return data;
}

export async function updateMilestoneRecord(
  supabase: ProjectClient,
  organizationId: string,
  milestoneId: string,
  status: MilestoneStatus,
): Promise<Milestone> {
  const { data, error } = await supabase.from("project_milestones").update({
    status,
    completed_at: status === "completed" ? new Date().toISOString() : null,
  }).eq("id", milestoneId).eq("organization_id", organizationId).select("*").single();
  if (error) throw error;
  return data;
}

export async function updateTaskRecord(
  supabase: ProjectClient,
  organizationId: string,
  taskId: string,
  status: TaskStatus,
): Promise<Task> {
  const { data, error } = await supabase.from("tasks").update({
    status,
    completed_at: status === "done" ? new Date().toISOString() : null,
  }).eq("id", taskId).eq("organization_id", organizationId).select("*").single();
  if (error) throw error;
  return data;
}

export async function createTaskCommentRecord(
  supabase: ProjectClient,
  input: CreateTaskCommentInput,
) {
  const { data, error } = await supabase.from("task_comments").insert(input).select("*").single();
  if (error) throw error;
  return data;
}
