"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { CalendarClock, CheckCircle2, Circle, Filter, Search } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { getProjectWorkspaceData, updateTaskRecord } from "./service";
import { formatDate, getErrorMessage, label } from "./format";
import type { Project, Task, TaskStatus } from "./types";

const statuses: TaskStatus[] = ["backlog", "todo", "in_progress", "review", "blocked", "done"];

function isOverdue(task: Task) {
  return Boolean(task.due_at && task.status !== "done" && new Date(task.due_at).getTime() < Date.now());
}

export function TasksOverview({ organizationId, role }: { organizationId: string; role: string }) {
  const supabase = useMemo(() => createClient(), []);
  const [tasks, setTasks] = useState<Task[]>([]);
  const [projects, setProjects] = useState<Project[]>([]);
  const [members, setMembers] = useState<{ user_id: string; full_name: string | null }[]>([]);
  const [currentUserId, setCurrentUserId] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [savingTaskId, setSavingTaskId] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [query, setQuery] = useState("");
  const [filter, setFilter] = useState<"all" | "open" | "mine" | "overdue">("all");
  const requestIdRef = useRef(0);

  const load = useCallback(async () => {
    const requestId = ++requestIdRef.current;
    setLoading(true);
    setError(null);
    setNotice(null);
    try {
      const data = await getProjectWorkspaceData(supabase, organizationId);
      if (requestId !== requestIdRef.current) return;
      setTasks(data.tasks);
      setProjects(data.projects);
      setMembers(data.members);
      setCurrentUserId(data.currentUserId);
    } catch (loadError) {
      if (requestId === requestIdRef.current) {
        setTasks([]);
        setProjects([]);
        setMembers([]);
        setCurrentUserId(null);
        setError(getErrorMessage(loadError));
      }
    } finally {
      if (requestId === requestIdRef.current) setLoading(false);
    }
  }, [organizationId, supabase]);

  useEffect(() => {
    requestIdRef.current += 1;
    setTasks([]);
    setProjects([]);
    setMembers([]);
    setCurrentUserId(null);
    void load();
    return () => {
      requestIdRef.current += 1;
    };
  }, [load]);

  const projectNames = useMemo(() => new Map(projects.map((project) => [project.id, project.name])), [projects]);
  const memberNames = useMemo(() => new Map(members.map((member) => [member.user_id, member.full_name || "Unnamed member"])), [members]);
  const visibleTasks = useMemo(() => tasks
    .filter((task) => {
      const matchesQuery = [task.title, projectNames.get(task.project_id) ?? ""]
        .some((value) => value.toLowerCase().includes(query.toLowerCase()));
      if (!matchesQuery) return false;
      if (filter === "open") return task.status !== "done";
      if (filter === "mine") return task.status !== "done" && Boolean(currentUserId && task.assignee_id === currentUserId);
      if (filter === "overdue") return isOverdue(task);
      return true;
    })
    .sort((a, b) => {
      if (!a.due_at && !b.due_at) return 0;
      if (!a.due_at) return 1;
      if (!b.due_at) return -1;
      return new Date(a.due_at).getTime() - new Date(b.due_at).getTime();
    }), [tasks, projectNames, query, filter, currentUserId]);

  const counts = useMemo(() => ({
    open: tasks.filter((task) => task.status !== "done").length,
    mine: tasks.filter((task) => Boolean(currentUserId && task.assignee_id === currentUserId && task.status !== "done")).length,
    overdue: tasks.filter(isOverdue).length,
    done: tasks.filter((task) => task.status === "done").length,
  }), [tasks, currentUserId]);

  async function changeStatus(task: Task, status: TaskStatus) {
    setSavingTaskId(task.id);
    setError(null);
    setNotice(null);
    try {
      const updated = await updateTaskRecord(supabase, organizationId, task.id, status);
      setTasks((current) => current.map((item) => item.id === updated.id ? updated : item));
      setNotice("Task status updated.");
    } catch (updateError) {
      setError(getErrorMessage(updateError));
    } finally {
      setSavingTaskId(null);
    }
  }

  const canManageAll = ["owner", "admin", "manager"].includes(role);

  return (
    <section className="projects-panel" style={{ display: "grid", gap: 16 }}>
      <div className="metrics-grid task-metrics">
        <article className="metric-card"><div className="metric-top"><span>Open tasks</span><span className="task-metric-icon task-icon-purple"><Circle size={17} /></span></div><div className="metric-value">{counts.open}</div><div className="metric-foot">Across all projects</div></article>
        <article className="metric-card"><div className="metric-top"><span>Assigned to me</span><span className="task-metric-icon task-icon-blue"><CheckCircle2 size={17} /></span></div><div className="metric-value">{counts.mine}</div><div className="metric-foot">Still in progress</div></article>
        <article className="metric-card"><div className="metric-top"><span>Overdue</span><span className="task-metric-icon task-icon-orange"><CalendarClock size={17} /></span></div><div className="metric-value">{counts.overdue}</div><div className="metric-foot">Past due date, not completed</div></article>
        <article className="metric-card"><div className="metric-top"><span>Completed</span><span className="task-metric-icon task-icon-green"><CheckCircle2 size={17} /></span></div><div className="metric-value">{counts.done}</div><div className="metric-foot">Completed project tasks</div></article>
      </div>

      <section className="panel leads-panel task-list-panel">
        <div className="panel-heading">
          <div><div className="task-section-kicker">DELIVERY MANAGEMENT</div><h2>All project tasks</h2><p>Review ownership, deadlines, and progress in one place.</p></div>
          <button type="button" className="secondary-button" onClick={() => void load()} disabled={loading}>Refresh</button>
        </div>
        <div className="table-toolbar" style={{ flexWrap: "wrap" }}>
          <div className="table-search"><Search size={15}/><input aria-label="Search tasks" placeholder="Search task or project…" value={query} onChange={(event) => setQuery(event.target.value)}/></div>
          <label className="filter-select"><Filter size={14}/><select aria-label="Filter tasks" value={filter} onChange={(event) => setFilter(event.target.value as typeof filter)}><option value="all">All tasks</option><option value="open">Open tasks</option><option value="mine">Assigned to me</option><option value="overdue">Overdue</option></select></label>
        </div>

        {error && <div role="alert" className="empty-state" style={{ color: "#b42318" }}>{error}</div>}
        {notice && <p role="status" style={{ color: "var(--green)", fontSize: 12 }}>{notice}</p>}
        <div className="table-scroll">
          <table>
            <thead><tr><th>TASK</th><th>PROJECT</th><th>ASSIGNEE</th><th>PRIORITY</th><th>DUE DATE</th><th>STATUS</th></tr></thead>
            <tbody>
              {visibleTasks.map((task) => {
                const overdue = isOverdue(task);
                const canUpdate = canManageAll || (role === "sales" && task.assignee_id === currentUserId);
                return <tr key={task.id}>
                  <td><strong>{task.title}</strong>{overdue && <small style={{ display: "block", color: "#b42318" }}>Overdue</small>}</td>
                  <td>{projectNames.get(task.project_id) ?? "Project unavailable"}</td>
                  <td>{task.assignee_id ? memberNames.get(task.assignee_id) ?? "Unknown member" : "Unassigned"}</td>
                  <td><span className={`task-priority priority-${task.priority}`}>{label(task.priority)}</span></td>
                  <td>{task.due_at ? formatDate(task.due_at) : "No deadline"}</td>
                  <td><select className={`inline-status task-status-select status-${task.status}`} aria-label={`Status for ${task.title}`} value={task.status} disabled={!canUpdate || savingTaskId === task.id} onChange={(event) => void changeStatus(task, event.target.value as TaskStatus)}>{statuses.map((status) => <option key={status} value={status}>{label(status)}</option>)}</select></td>
                </tr>;
              })}
            </tbody>
          </table>
          {!loading && visibleTasks.length === 0 && <div className="empty-state">{tasks.length === 0 ? "No project tasks yet. Create tasks from a project workspace." : "No tasks match this filter."}</div>}
          {loading && <div className="empty-state task-loading">Loading project tasks…</div>}
        </div>
        <div className="table-footer"><span>Showing <strong>{visibleTasks.length}</strong> of <strong>{tasks.length}</strong> tasks</span><span>{canManageAll ? "Project managers can update all tasks." : "You can update tasks assigned to you."}</span></div>
      </section>
    </section>
  );
}
