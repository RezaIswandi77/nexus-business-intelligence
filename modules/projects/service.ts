import type { SupabaseClient } from "@supabase/supabase-js";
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

export async function getProjectWorkspaceData(
  supabase: ProjectClient,
  organizationId: string,
): Promise<ProjectWorkspaceData> {
  const [{ data: authData, error: authError }, projectResult, customerResult, memberResult, taskResult] = await Promise.all([
    supabase.auth.getUser(),
    supabase.from("projects").select("*").eq("organization_id", organizationId).order("created_at", { ascending: false }),
    supabase.from("customers").select("id,name,company").eq("organization_id", organizationId).order("name"),
    supabase.from("memberships").select("user_id,role").eq("organization_id", organizationId),
    supabase.from("tasks").select("*").eq("organization_id", organizationId).order("created_at", { ascending: false }),
  ]);

  if (authError) throw authError;
  const failure = projectResult.error ?? customerResult.error ?? memberResult.error ?? taskResult.error;
  if (failure) throw failure;

  const memberRows = memberResult.data ?? [];
  const profileResult = memberRows.length
    ? await supabase.from("profiles").select("id,full_name").in("id", memberRows.map((member) => member.user_id))
    : { data: [], error: null };
  if (profileResult.error) throw profileResult.error;

  const profileNames = new Map((profileResult.data ?? []).map((profile) => [profile.id, profile.full_name]));
  return {
    currentUserId: authData.user?.id ?? null,
    projects: projectResult.data ?? [],
    customers: customerResult.data ?? [],
    members: memberRows.map((member) => ({
      user_id: member.user_id,
      role: member.role,
      full_name: profileNames.get(member.user_id) ?? null,
    })),
    tasks: taskResult.data ?? [],
  };
}

export async function getProjectDetails(
  supabase: ProjectClient,
  organizationId: string,
  projectId: string,
): Promise<ProjectDetailsData> {
  const [taskResult, milestoneResult, commentResult] = await Promise.all([
    supabase.from("tasks").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("created_at", { ascending: false }),
    supabase.from("project_milestones").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("due_date"),
    supabase.from("task_comments").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("created_at", { ascending: true }).limit(150),
  ]);
  const failure = taskResult.error ?? milestoneResult.error ?? commentResult.error;
  if (failure) throw failure;
  return {
    tasks: taskResult.data ?? [],
    milestones: milestoneResult.data ?? [],
    comments: commentResult.data ?? [],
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
