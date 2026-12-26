"use client";

import { useCallback, useEffect, useMemo, useRef, useState, type FormEvent } from "react";
import {
  ArrowLeft,
  CalendarDays,
  CheckCircle2,
  Circle,
  Clock3,
  FolderKanban,
  MessageSquare,
  Plus,
  RefreshCw,
  Users,
} from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import type { Database } from "@/types/database";

type Project = Database["public"]["Tables"]["projects"]["Row"];
type Task = Database["public"]["Tables"]["tasks"]["Row"];
type Milestone = Database["public"]["Tables"]["project_milestones"]["Row"];
type TaskComment = Database["public"]["Tables"]["task_comments"]["Row"];
type Customer = Pick<Database["public"]["Tables"]["customers"]["Row"], "id" | "name" | "company">;
type Member = { user_id: string; role: string; full_name: string | null };

type ProjectStatus = "planning" | "active" | "on_hold" | "completed" | "cancelled";
type TaskStatus = "backlog" | "todo" | "in_progress" | "review" | "blocked" | "done";

const projectStatuses: ProjectStatus[] = ["planning", "active", "on_hold", "completed", "cancelled"];
const taskStatuses: TaskStatus[] = ["backlog", "todo", "in_progress", "review", "blocked", "done"];

function formatMoney(value: number, currency: string) {
  try {
    return new Intl.NumberFormat("id-ID", { style: "currency", currency, maximumFractionDigits: 0 }).format(value);
  } catch {
    return `${currency} ${value.toLocaleString("id-ID")}`;
  }
}

function formatDate(value: string | null) {
  if (!value) return "No deadline";
  return new Date(`${value.slice(0, 10)}T00:00:00`).toLocaleDateString("id-ID", {
    day: "numeric",
    month: "short",
    year: "numeric",
  });
}

function memberRoleLabel(value: string) {\n  if (value === "manager") return "Project manager";\n  if (value === "sales") return "Team member";\n  return label(value);\n}\n\nfunction label(value: string) {
  return value.replaceAll("_", " ").replace(/\b\w/g, (letter) => letter.toUpperCase());
}

export function ProjectsPanel({ organizationId, role }: { organizationId: string; role: string }) {
  const supabase = useMemo(() => createClient(), []);
  const canManage = ["owner", "admin", "manager"].includes(role);
  const canComment = ["owner", "admin", "manager", "sales"].includes(role);
  const [projects, setProjects] = useState<Project[]>([]);
  const [customers, setCustomers] = useState<Customer[]>([]);
  const [members, setMembers] = useState<Member[]>([]);
  const [tasks, setTasks] = useState<Task[]>([]);
  const [milestones, setMilestones] = useState<Milestone[]>([]);
  const [comments, setComments] = useState<TaskComment[]>([]);
  const [selectedProjectId, setSelectedProjectId] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [currentUserId, setCurrentUserId] = useState<string | null>(null);
  const workspaceRequestId = useRef(0);
  const detailRequestId = useRef(0);
  const [detailLoading, setDetailLoading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [showProjectForm, setShowProjectForm] = useState(false);
  const [projectForm, setProjectForm] = useState({
    name: "",
    customer_id: "",
    description: "",
    project_type: "fixed_price",
    due_date: "",
    budget: "0",
    currency: "IDR",
    project_manager_id: "",
  });
  const [taskForm, setTaskForm] = useState({ title: "", priority: "medium", assignee_id: "", due_at: "" });
  const [milestoneTitle, setMilestoneTitle] = useState("");
  const [commentDrafts, setCommentDrafts] = useState<Record<string, string>>({});
  const [filter, setFilter] = useState<"all" | ProjectStatus>("all");
  const [search, setSearch] = useState("");

  const loadWorkspaceData = useCallback(async () => {
    const requestId = ++workspaceRequestId.current;
    setLoading(true);
    setError(null);
    const { data: authData } = await supabase.auth.getUser();
    if (requestId !== workspaceRequestId.current) return;
    setCurrentUserId(authData.user?.id ?? null);
    const [projectResult, customerResult, memberResult, taskResult] = await Promise.all([
      supabase.from("projects").select("*").eq("organization_id", organizationId).order("created_at", { ascending: false }),
      supabase.from("customers").select("id,name,company").eq("organization_id", organizationId).order("name"),
      supabase.from("memberships").select("user_id,role").eq("organization_id", organizationId),
      supabase.from("tasks").select("*").eq("organization_id", organizationId).order("created_at", { ascending: false }),
    ]);

    if (requestId !== workspaceRequestId.current) return;
    const failure = projectResult.error ?? customerResult.error ?? memberResult.error ?? taskResult.error;
    if (failure) {
      setError(failure.message);
      setLoading(false);
      return;
    }

    const memberRows = memberResult.data ?? [];
    const profileResult = memberRows.length
      ? await supabase.from("profiles").select("id,full_name").in("id", memberRows.map((member) => member.user_id))
      : { data: [], error: null };
    if (requestId !== workspaceRequestId.current) return;
    if (profileResult.error) {
      setError(profileResult.error.message);
      setLoading(false);
      return;
    }

    const profileNames = new Map((profileResult.data ?? []).map((profile) => [profile.id, profile.full_name]));
    setProjects(projectResult.data ?? []);
    setCustomers(customerResult.data ?? []);
    setMembers(memberRows.map((member) => ({
      user_id: member.user_id,
      role: member.role,
      full_name: profileNames.get(member.user_id) ?? null,
    })));
    setTasks(taskResult.data ?? []);
    setSelectedProjectId((current) => current && (projectResult.data ?? []).some((project) => project.id === current)
      ? current
      : (projectResult.data?.[0]?.id ?? null));
    setLoading(false);
  }, [organizationId, supabase]);

  const loadProjectDetails = useCallback(async (projectId: string) => {
    const requestId = ++detailRequestId.current;
    setDetailLoading(true);
    const [taskResult, milestoneResult, commentResult] = await Promise.all([
      supabase.from("tasks").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("created_at", { ascending: false }),
      supabase.from("project_milestones").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("due_date"),
      supabase.from("task_comments").select("*").eq("organization_id", organizationId).eq("project_id", projectId).order("created_at", { ascending: true }).limit(150),
    ]);
    if (requestId !== detailRequestId.current) return;
    const failure = taskResult.error ?? milestoneResult.error ?? commentResult.error;
    if (failure) setError(failure.message);
    else {
      setTasks((current) => [...current.filter((task) => task.project_id !== projectId), ...(taskResult.data ?? [])]);
      setMilestones(milestoneResult.data ?? []);
      setComments(commentResult.data ?? []);
    }
    setDetailLoading(false);
  }, [organizationId, supabase]);

  useEffect(() => {
    void loadWorkspaceData();
    return () => { workspaceRequestId.current += 1; };
  }, [loadWorkspaceData]);

  useEffect(() => {
    if (selectedProjectId) void loadProjectDetails(selectedProjectId);
    else {
      detailRequestId.current += 1;
      setMilestones([]);
      setComments([]);
    }
    return () => { detailRequestId.current += 1; };
  }, [loadProjectDetails, selectedProjectId]);

  const selectedProject = projects.find((project) => project.id === selectedProjectId) ?? null;
  const customerById = useMemo(() => new Map(customers.map((customer) => [customer.id, customer])), [customers]);
  const memberById = useMemo(() => new Map(members.map((member) => [member.user_id, member])), [members]);
  const visibleProjects = projects.filter((project) => {
    const customer = customerById.get(project.customer_id);
    const matchesStatus = filter === "all" || project.status === filter;
    const term = search.trim().toLowerCase();
    const matchesSearch = !term || project.name.toLowerCase().includes(term)
      || customer?.name.toLowerCase().includes(term)
      || customer?.company?.toLowerCase().includes(term);
    return matchesStatus && matchesSearch;
  });
  const selectedTasks = tasks.filter((task) => task.project_id === selectedProjectId);
  const completedTasks = selectedTasks.filter((task) => task.status === "done").length;

  async function createProject(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!canManage || !projectForm.customer_id || !projectForm.name.trim()) return;
    setSaving(true);
    setError(null);
    const { data, error: insertError } = await supabase.from("projects").insert({
      organization_id: organizationId,
      customer_id: projectForm.customer_id,
      name: projectForm.name.trim(),
      description: projectForm.description.trim() || null,
      project_type: projectForm.project_type,
      due_date: projectForm.due_date || null,
      budget: Math.max(0, Number(projectForm.budget) || 0),
      currency: projectForm.currency.toUpperCase(),
      project_manager_id: projectForm.project_manager_id || null,
    }).select("*").single();
    if (insertError) setError(insertError.message);
    else {
      setProjects((current) => [data, ...current]);
      setSelectedProjectId(data.id);
      setProjectForm({ name: "", customer_id: "", description: "", project_type: "fixed_price", due_date: "", budget: "0", currency: "IDR", project_manager_id: "" });
      setShowProjectForm(false);
      setNotice("Project created.");
    }
    setSaving(false);
  }

  async function createTask(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!selectedProject || !canManage || !taskForm.title.trim()) return;
    setSaving(true);
    setError(null);
    const { data, error: insertError } = await supabase.from("tasks").insert({
      organization_id: organizationId,
      project_id: selectedProject.id,
      title: taskForm.title.trim(),
      priority: taskForm.priority,
      assignee_id: taskForm.assignee_id || null,
      due_at: taskForm.due_at ? new Date(taskForm.due_at).toISOString() : null,
    }).select("*").single();
    if (insertError) setError(insertError.message);
    else {
      setTasks((current) => [data, ...current]);
      setTaskForm({ title: "", priority: "medium", assignee_id: "", due_at: "" });
      setNotice("Task added.");
    }
    setSaving(false);
  }

  async function createMilestone(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!selectedProject || !canManage || !milestoneTitle.trim()) return;
    setSaving(true);
    const { data, error: insertError } = await supabase.from("project_milestones").insert({
      organization_id: organizationId,
      project_id: selectedProject.id,
      title: milestoneTitle.trim(),
    }).select("*").single();
    if (insertError) setError(insertError.message);
    else {
      setMilestones((current) => [...current, data]);
      setMilestoneTitle("");
      setNotice("Milestone added.");
    }
    setSaving(false);
  }

  async function updateProjectStatus(status: ProjectStatus) {
    if (!selectedProject || !canManage) return;
    const { data, error: updateError } = await supabase.from("projects").update({ status }).eq("id", selectedProject.id).eq("organization_id", organizationId).select("*").single();
    if (updateError) setError(updateError.message);
    else setProjects((current) => current.map((project) => project.id === data.id ? data : project));
  }

  async function updateMilestoneStatus(milestone: Milestone, status: "pending" | "in_progress" | "completed" | "cancelled") {
    if (!canManage) return;
    const { data, error: updateError } = await supabase.from("project_milestones").update({ status, completed_at: status === "completed" ? new Date().toISOString() : null }).eq("id", milestone.id).eq("organization_id", organizationId).select("*").single();
    if (updateError) setError(updateError.message);
    else setMilestones((current) => current.map((item) => item.id === data.id ? data : item));
  }

  async function updateTaskStatus(task: Task, status: TaskStatus) {
    if (!canManage && (role === "viewer" || task.assignee_id !== currentUserId)) return;
    const { data, error: updateError } = await supabase.from("tasks").update({ status, completed_at: status === "done" ? new Date().toISOString() : null }).eq("id", task.id).eq("organization_id", organizationId).select("*").single();
    if (updateError) setError(updateError.message);
    else setTasks((current) => current.map((item) => item.id === data.id ? data : item));
  }

  async function addComment(event: FormEvent<HTMLFormElement>, taskId: string) {
    event.preventDefault();
    if (!selectedProject) return;
    const body = (commentDrafts[taskId] ?? "").trim();
    if (!body) return;
    const { data, error: insertError } = await supabase.from("task_comments").insert({
      organization_id: organizationId,
      project_id: selectedProject.id,
      task_id: taskId,
      body,
    }).select("*").single();
    if (insertError) setError(insertError.message);
    else {
      setComments((current) => [...current, data]);
      setCommentDrafts((current) => ({ ...current, [taskId]: "" }));
    }
  }

  if (loading) {
    return <section className="projects-panel"><div className="projects-loading"><RefreshCw size={18} className="spin"/> Loading agency projects…</div></section>;
  }

  return (
    <section className="projects-panel">
      <div className="projects-heading">
        <div>
          <div className="projects-eyebrow"><FolderKanban size={14}/> DELIVERY WORKSPACE</div>
          <h2>Projects & delivery</h2>
          <p>Track client work, milestones, tasks, and team discussions.</p>
        </div>
        {canManage && <button className="primary-button" onClick={() => { setSelectedProjectId(null); setShowProjectForm((open) => !open); }}>
          <Plus size={15}/> New project
        </button>}
      </div>

      {error && <div className="projects-alert" role="alert">{error}</div>}
      {notice && <div className="projects-notice" role="status">{notice}</div>}

      {showProjectForm && canManage && (
        <form className="projects-form" onSubmit={createProject}>
          <div className="projects-form-title"><h3>Create project</h3><span>Start with the client and delivery scope.</span></div>
          <div className="projects-form-grid">
            <label>Project name<input required maxLength={160} value={projectForm.name} onChange={(event) => setProjectForm((form) => ({ ...form, name: event.target.value }))} placeholder="Website redesign" /></label>
            <label>Client<select required value={projectForm.customer_id} onChange={(event) => setProjectForm((form) => ({ ...form, customer_id: event.target.value }))}><option value="">Choose a client</option>{customers.map((customer) => <option key={customer.id} value={customer.id}>{customer.name}{customer.company ? ` · ${customer.company}` : ""}</option>)}</select></label>
            <label>Project type<select value={projectForm.project_type} onChange={(event) => setProjectForm((form) => ({ ...form, project_type: event.target.value }))}><option value="fixed_price">Fixed price</option><option value="retainer">Monthly retainer</option><option value="hourly">Hourly service</option></select></label>
            <label>Project manager<select value={projectForm.project_manager_id} onChange={(event) => setProjectForm((form) => ({ ...form, project_manager_id: event.target.value }))}><option value="">Unassigned</option>{members.filter((member) => ["owner", "admin", "manager"].includes(member.role)).map((member) => <option key={member.user_id} value={member.user_id}>{member.full_name || member.user_id.slice(0, 8)} · {memberRoleLabel(member.role)}</option>)}</select></label>
            <label>Due date<input type="date" value={projectForm.due_date} onChange={(event) => setProjectForm((form) => ({ ...form, due_date: event.target.value }))}/></label>
            <label>Budget<input type="number" min="0" step="1000" value={projectForm.budget} onChange={(event) => setProjectForm((form) => ({ ...form, budget: event.target.value }))}/></label>
            <label>Currency<input pattern="[A-Za-z]{3}" maxLength={3} minLength={3} value={projectForm.currency} onChange={(event) => setProjectForm((form) => ({ ...form, currency: event.target.value.toUpperCase() }))}/></label>
            <label className="projects-form-wide">Description<textarea rows={2} maxLength={4000} value={projectForm.description} onChange={(event) => setProjectForm((form) => ({ ...form, description: event.target.value }))} placeholder="What will the agency deliver?"/></label>
          </div>
          {!customers.length && <p className="projects-help">Add a client in the Clients section before creating a project.</p>}
          <div className="projects-form-actions"><button type="button" className="secondary-button" onClick={() => setShowProjectForm(false)}>Cancel</button><button className="primary-button" disabled={saving || !customers.length}>{saving ? "Saving…" : "Create project"}</button></div>
        </form>
      )}

      {selectedProject ? (
        <div className="project-detail">
          <button className="projects-back" onClick={() => setSelectedProjectId(null)}><ArrowLeft size={14}/> All projects</button>
          <div className="project-detail-heading">
            <div><span className={`project-status status-${selectedProject.status}`}>{label(selectedProject.status)}</span><h3>{selectedProject.name}</h3><p>{customerById.get(selectedProject.customer_id)?.name ?? "Client"} · {label(selectedProject.project_type)}</p></div>
            {canManage && <label className="project-status-control">Project status<select aria-label="Project status" value={selectedProject.status} onChange={(event) => void updateProjectStatus(event.target.value as ProjectStatus)}>{projectStatuses.map((status) => <option key={status} value={status}>{label(status)}</option>)}</select></label>}
            <div className="project-detail-budget"><span>Project budget</span><strong>{formatMoney(Number(selectedProject.budget), selectedProject.currency)}</strong></div>
          </div>
          {selectedProject.description && <p className="project-description">{selectedProject.description}</p>}
          <div className="project-meta-row"><span><CalendarDays size={14}/> Due {formatDate(selectedProject.due_date)}</span><span><Users size={14}/> {selectedProject.project_manager_id ? memberById.get(selectedProject.project_manager_id)?.full_name ?? "Project manager assigned" : "No project manager"}</span><span><CheckCircle2 size={14}/> {completedTasks}/{selectedTasks.length} tasks done</span></div>

          <div className="project-detail-grid">
            <div className="project-section">
              <div className="project-section-heading"><div><h4>Tasks</h4><p>Work items assigned to your team.</p></div><span>{selectedTasks.length} total</span></div>
              {canManage && <form className="inline-create-form" onSubmit={createTask}>
                <input required maxLength={200} value={taskForm.title} onChange={(event) => setTaskForm((form) => ({ ...form, title: event.target.value }))} placeholder="Add a task…"/>
                <select aria-label="Task priority" value={taskForm.priority} onChange={(event) => setTaskForm((form) => ({ ...form, priority: event.target.value }))}><option value="low">Low</option><option value="medium">Medium</option><option value="high">High</option><option value="urgent">Urgent</option></select>
                <select aria-label="Assign task" value={taskForm.assignee_id} onChange={(event) => setTaskForm((form) => ({ ...form, assignee_id: event.target.value }))}><option value="">Unassigned</option>{members.filter((member) => member.role !== "viewer").map((member) => <option key={member.user_id} value={member.user_id}>{member.full_name || member.user_id.slice(0, 8)}</option>)}</select>
                <input type="datetime-local" aria-label="Task deadline" value={taskForm.due_at} onChange={(event) => setTaskForm((form) => ({ ...form, due_at: event.target.value }))}/>
                <button className="primary-button" disabled={saving}><Plus size={14}/></button>
              </form>}
              {detailLoading ? <div className="projects-loading">Loading tasks…</div> : selectedTasks.length ? <div className="project-task-list">
                {selectedTasks.map((task) => {
                  const taskComments = comments.filter((comment) => comment.task_id === task.id);
                  return <article className="project-task" key={task.id}>
                    <div className="project-task-main"><span className={`task-priority priority-${task.priority}`}>{label(task.priority)}</span><strong>{task.title}</strong><small>{task.assignee_id ? memberById.get(task.assignee_id)?.full_name ?? "Assigned member" : "Unassigned"} · {task.due_at ? new Date(task.due_at).toLocaleDateString("id-ID") : "No deadline"}</small></div>
                    {canManage || (role !== "viewer" && task.assignee_id === currentUserId) ? <select aria-label={`Status for ${task.title}`} value={task.status} onChange={(event) => void updateTaskStatus(task, event.target.value as TaskStatus)}>{taskStatuses.map((status) => <option key={status} value={status}>{label(status)}</option>)}</select> : <span className={`task-status status-${task.status}`}>{label(task.status)}</span>}
                    <div className="task-comments"><div className="task-comments-heading"><MessageSquare size={13}/>{taskComments.length} comments</div>
                      {taskComments.map((comment) => <p className="task-comment" key={comment.id}>{comment.body}<time>{new Date(comment.created_at).toLocaleString("id-ID")}</time></p>)}
                      {canComment && <form className="task-comment-form" onSubmit={(event) => void addComment(event, task.id)}><input aria-label={`Comment on ${task.title}`} value={commentDrafts[task.id] ?? ""} onChange={(event) => setCommentDrafts((current) => ({ ...current, [task.id]: event.target.value }))} placeholder="Write a team update…"/><button type="submit" disabled={!(commentDrafts[task.id] ?? "").trim()} aria-label="Send comment"><MessageSquare size={14}/></button></form>}
                    </div>
                  </article>;
                })}
              </div> : <div className="projects-empty-inline"><Circle size={18}/> No tasks yet. Add the first work item.</div>}
            </div>

            <aside className="project-section milestones-section">
              <div className="project-section-heading"><div><h4>Milestones</h4><p>Key delivery checkpoints.</p></div><span>{milestones.length}</span></div>
              {canManage && <form className="milestone-create-form" onSubmit={createMilestone}><input required maxLength={160} value={milestoneTitle} onChange={(event) => setMilestoneTitle(event.target.value)} placeholder="Add a milestone…"/><button className="secondary-button" disabled={saving}><Plus size={14}/></button></form>}
              {milestones.length ? <div className="milestone-list">{milestones.map((milestone) => <div className="milestone-row" key={milestone.id}><span className={milestone.status === "completed" ? "milestone-check done" : "milestone-check"}>{milestone.status === "completed" ? <CheckCircle2 size={15}/> : <Circle size={15}/>}</span><div><strong>{milestone.title}</strong><small>{milestone.due_date ? formatDate(milestone.due_date) : label(milestone.status)}</small>{canManage && <select aria-label={`Status for ${milestone.title}`} value={milestone.status} onChange={(event) => void updateMilestoneStatus(milestone, event.target.value as "pending" | "in_progress" | "completed" | "cancelled")}><option value="pending">Pending</option><option value="in_progress">In progress</option><option value="completed">Completed</option><option value="cancelled">Cancelled</option></select>}</div></div>)}</div> : <div className="projects-empty-inline">No milestones added.</div>}
            </aside>
          </div>
        </div>
      ) : (
        <>
          <div className="projects-toolbar"><input aria-label="Search projects" value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Search projects or clients…"/><select aria-label="Filter projects" value={filter} onChange={(event) => setFilter(event.target.value as "all" | ProjectStatus)}><option value="all">All statuses</option>{projectStatuses.map((status) => <option key={status} value={status}>{label(status)}</option>)}</select><button className="secondary-button" onClick={() => void loadWorkspaceData()}><RefreshCw size={14}/> Refresh</button></div>
          {visibleProjects.length ? <div className="projects-grid">{visibleProjects.map((project) => {
            const customer = customerById.get(project.customer_id);
            const projectTasks = tasks.filter((task) => task.project_id === project.id);
            const done = projectTasks.filter((task) => task.status === "done").length;
            const percent = projectTasks.length ? Math.round((done / projectTasks.length) * 100) : 0;
            return <button className="project-card" key={project.id} onClick={() => { setShowProjectForm(false); setSelectedProjectId(project.id); }}>
              <div className="project-card-top"><span className={`project-status status-${project.status}`}>{label(project.status)}</span><span className="project-type">{label(project.project_type)}</span></div>
              <h3>{project.name}</h3><p>{customer?.name ?? "Client"}{customer?.company ? ` · ${customer.company}` : ""}</p>
              <div className="project-card-progress"><div><span>Task progress</span><strong>{percent}%</strong></div><div className="progress-track"><i style={{ width: `${percent}%` }}/></div></div>
              <div className="project-card-footer"><span><CalendarDays size={13}/>{formatDate(project.due_date)}</span><strong>{formatMoney(Number(project.budget), project.currency)}</strong></div>
            </button>;
          })}</div> : <div className="projects-empty"><FolderKanban size={28}/><h3>{projects.length ? "No matching projects" : "No projects yet"}</h3><p>{projects.length ? "Change the search or status filter." : "Create a project to start managing client delivery in Nexus."}</p>{!projects.length && canManage && customers.length > 0 && <button className="primary-button" onClick={() => setShowProjectForm(true)}><Plus size={15}/> Create first project</button>}</div>}
        </>
      )}
    </section>
  );
}
