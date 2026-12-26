"use client";

import { FormEvent, useCallback, useEffect, useMemo, useRef, useState } from "react";
import type { Database } from "@/types/database";
import {
  Activity, ArrowUpRight, Bell, BriefcaseBusiness, CalendarDays,
  ChevronDown, Download, Filter, LayoutDashboard, LogOut, Menu,
  MoreHorizontal, Plus, Search, Settings2, Sparkles, Target, TrendingUp, Users, X, Zap, Trash2, Pencil
} from "lucide-react";
import { createClient } from "@/lib/supabase/client";

type Lead = {
  id: string; name: string; company: string | null; email: string | null;
  estimated_value: number | string; status: string; created_at: string;
};
type Deal = { id: string; title: string; value: number | string; stage: string; probability: number };
type Customer = { id: string; name: string; email: string | null; phone: string | null; company: string | null; status: "active" | "inactive" | "prospect"; notes: string | null; created_at: string };
type TeamMember = { id: string; membership_id: string; full_name: string | null; avatar_url: string | null; role: string; joined_at: string; is_current_user: boolean };
type AuditLog = { id: number; action: string; entity_type: string; entity_id: string | null; created_at: string };
type ActivityItem = { id: string; type: string; title: string; description: string | null; due_at: string | null; completed_at: string | null; created_at: string };
type SalesTarget = { id: string; target_amount: number | string; period_start: string; period_end: string };
type Membership = { organization_id: string; role: string; created_at: string; organizations: { id: string; name: string; slug: string } | null };
type View = "Overview" | "Leads" | "Pipeline" | "Customers" | "Analytics" | "Tasks" | "Team" | "Activity" | "Settings";
const navItems: { label: View; icon: typeof LayoutDashboard }[] = [
  { label: "Overview", icon: LayoutDashboard }, { label: "Leads", icon: Users },
  { label: "Pipeline", icon: TrendingUp }, { label: "Customers", icon: BriefcaseBusiness },
  { label: "Analytics", icon: Target }, { label: "Tasks", icon: CalendarDays },
];
const money = (n: number) => new Intl.NumberFormat("id-ID", { style: "currency", currency: "IDR", maximumFractionDigits: 0 }).format(n);
const dateKey = (date: Date) => `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, "0")}-${String(date.getDate()).padStart(2, "0")}`;
const friendlyError = (e: unknown) => e instanceof Error ? e.message : "Something went wrong. Please try again.";

export default function Dashboard() {
  const supabase = useMemo(() => createClient(), []);
  const [user, setUser] = useState<{ id: string; email?: string } | null>(null);
  const [authLoading, setAuthLoading] = useState(true);
  const [loading, setLoading] = useState(false);
  const [mode, setMode] = useState<"signin" | "signup" | "recovery">("signin");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [fullName, setFullName] = useState("");
  const [orgName, setOrgName] = useState("");
  const [organization, setOrganization] = useState<{ id: string; name: string; role: string } | null>(null);
  const [workspaces, setWorkspaces] = useState<{ id: string; name: string; role: string }[]>([]);
  const [showWorkspaceMenu, setShowWorkspaceMenu] = useState(false);
  const [isCreatingWorkspace, setIsCreatingWorkspace] = useState(false);
  const activeWorkspaceIdRef = useRef<string | null>(null);
  const workspaceLoadIdRef = useRef(0);
  const [leads, setLeads] = useState<Lead[]>([]);
  const [deals, setDeals] = useState<Deal[]>([]);
  const [customers, setCustomers] = useState<Customer[]>([]);
  const [teamMembers, setTeamMembers] = useState<TeamMember[]>([]);
  const [inviteEmail, setInviteEmail] = useState("");
  const [inviteRole, setInviteRole] = useState("sales");
  const [auditLogs, setAuditLogs] = useState<AuditLog[]>([]);
  const [activities, setActivities] = useState<ActivityItem[]>([]);
  const [salesTarget, setSalesTarget] = useState<SalesTarget | null>(null);
  const [targetAmount, setTargetAmount] = useState("0");
  const [activityForm, setActivityForm] = useState({ title: "", type: "task", description: "", due_at: "" });
  const [showCustomerModal, setShowCustomerModal] = useState(false);
  const [customerForm, setCustomerForm] = useState({ name: "", company: "", email: "", phone: "", status: "active" as Customer["status"], notes: "" });
  const [activeNav, setActiveNav] = useState<View>("Overview");
  const [query, setQuery] = useState("");
  const [stageFilter, setStageFilter] = useState("all");
  const [showModal, setShowModal] = useState(false);
  const [showDealModal, setShowDealModal] = useState(false);
  const [dealForm, setDealForm] = useState({ title: "", value: "0", stage: "qualification", probability: "20" });
  const [mobileNav, setMobileNav] = useState(false);
  const [notice, setNotice] = useState("");
  const [workspaceName, setWorkspaceName] = useState("");
  const [editingLead, setEditingLead] = useState<Lead | null>(null);
  const [editingDeal, setEditingDeal] = useState<Deal | null>(null);
  const [editingCustomer, setEditingCustomer] = useState<Customer | null>(null);
  const [leadForm, setLeadForm] = useState({ name: "", company: "", email: "", value: "0" });

  const notify = (message: string) => setNotice(message);

  function exportCsv() {
    const columns: string[] = activeNav === "Customers"
      ? ["Name", "Company", "Email", "Phone", "Status", "Notes", "Created"]
      : activeNav === "Pipeline"
        ? ["Deal", "Value", "Stage", "Probability"]
        : ["Name", "Company", "Email", "Estimated value", "Status", "Created"];
    const rows: (string | number | null)[][] = activeNav === "Customers"
      ? filteredCustomers.map((item) => [item.name, item.company, item.email, item.phone, item.status, item.notes, item.created_at])
      : activeNav === "Pipeline"
        ? deals.map((item) => [item.title, item.value, item.stage, item.probability])
        : filtered.map((item) => [item.name, item.company, item.email, item.estimated_value, item.status, item.created_at]);
    if (!rows.length) {
      notify("No records available to export.");
      return;
    }
    const escapeCell = (value: string | number | null) => {
      const raw = String(value ?? "");
      const safe = typeof value === "string" && /^[\s]*[=+\-@]/.test(raw) ? "'" + raw : raw;
      return '"' + safe.replace(/"/g, '""') + '"';
    };
    const csv = [columns.map(escapeCell).join(","), ...rows.map((row) => row.map(escapeCell).join(","))].join("\r\n");
    const blob = new Blob(["\uFEFF", csv], { type: "text/csv;charset=utf-8;" });
    const url = URL.createObjectURL(blob);
    const anchor = document.createElement("a");
    anchor.href = url;
    anchor.download = `nexus-${activeNav.toLowerCase()}-${new Date().toISOString().slice(0, 10)}.csv`;
    document.body.appendChild(anchor);
    anchor.click();
    anchor.remove();
    window.setTimeout(() => URL.revokeObjectURL(url), 1000);
    notify(`Exported ${rows.length} records.`);
  }

  const loadWorkspace = useCallback(async (uid: string, preferredWorkspaceId?: string) => {
    const loadId = ++workspaceLoadIdRef.current;
    setLoading(true);
    try {
      const { data: memberships, error: membershipError } = await supabase
        .from("memberships")
        .select("organization_id, role, created_at, organizations(id, name, slug)")
        .eq("user_id", uid)
        .order("created_at", { ascending: true });
      if (membershipError) throw membershipError;
      if (loadId !== workspaceLoadIdRef.current) return;

      const membershipRows = (memberships ?? []) as unknown as Membership[];
      const availableWorkspaces = membershipRows
        .filter((membership) => membership.organizations)
        .map((membership) => ({
          id: membership.organization_id,
          name: membership.organizations!.name,
          role: membership.role,
        }));
      setWorkspaces(availableWorkspaces);

      const selectedWorkspaceId = preferredWorkspaceId ?? activeWorkspaceIdRef.current;
      const membership = membershipRows.find((item) => item.organization_id === selectedWorkspaceId && item.organizations)
        ?? membershipRows.find((item) => item.organizations);

      if (!membership?.organizations) {
        activeWorkspaceIdRef.current = null;
        setOrganization(null);
        setWorkspaceName("");
        setLeads([]);
        setDeals([]);
        setCustomers([]);
        setTeamMembers([]);
        setAuditLogs([]);
        setActivities([]);
        setSalesTarget(null);
        return;
      }

      const org = { id: membership.organization_id, name: membership.organizations.name, role: membership.role };
      activeWorkspaceIdRef.current = org.id;
      setOrganization(org);
      setWorkspaceName(org.name);
      setLeads([]);
      setDeals([]);
      setCustomers([]);
      setTeamMembers([]);
      setAuditLogs([]);
      setActivities([]);
      setSalesTarget(null);
      setTargetAmount("0");
      const today = new Date();
      const monthStart = dateKey(new Date(today.getFullYear(), today.getMonth(), 1));
      const monthEnd = dateKey(new Date(today.getFullYear(), today.getMonth() + 1, 0));
      const [leadResult, dealResult, customerResult, memberResult, auditResult, activityResult, targetResult] = await Promise.all([
        supabase.from("leads").select("id,name,company,email,estimated_value,status,created_at").eq("organization_id", org.id).order("created_at", { ascending: false }).limit(100),
        supabase.from("deals").select("id,title,value,stage,probability").eq("organization_id", org.id).order("created_at", { ascending: false }).limit(100),
        supabase.from("customers").select("id,name,email,phone,company,status,notes,created_at").eq("organization_id", org.id).order("created_at", { ascending: false }).limit(200),
        supabase.from("memberships").select("id,user_id,role,created_at").eq("organization_id", org.id).order("created_at", { ascending: true }).limit(100),
        supabase.from("audit_logs").select("id,action,entity_type,entity_id,created_at").eq("organization_id", org.id).order("created_at", { ascending: false }).limit(100),
        supabase.from("activities").select("id,type,title,description,due_at,completed_at,created_at").eq("organization_id", org.id).order("created_at", { ascending: false }).limit(100),
        supabase.from("sales_targets").select("id,target_amount,period_start,period_end").eq("organization_id", org.id).eq("period_start", monthStart).eq("period_end", monthEnd).order("created_at", { ascending: false }).limit(1),
      ]);
      if (leadResult.error) throw leadResult.error;
      if (dealResult.error) throw dealResult.error;
      if (customerResult.error) throw customerResult.error;
      if (memberResult.error) throw memberResult.error;
      const workspaceMembers = (memberResult.data ?? []) as { id: string; user_id: string; role: string; created_at: string }[];
      const memberIds = workspaceMembers.map((member) => member.user_id);
      let profiles: { id: string; full_name: string | null; avatar_url: string | null }[] = [];
      if (memberIds.length) {
        const { data: profileData, error: profileError } = await supabase.from("profiles").select("id,full_name,avatar_url").in("id", memberIds);
        if (profileError) throw profileError;
        profiles = profileData ?? [];
      }
      if (loadId !== workspaceLoadIdRef.current) return;
      setTeamMembers(workspaceMembers.map((member) => {
        const profile = profiles.find((item) => item.id === member.user_id);
        return { id: member.user_id, membership_id: member.id, full_name: profile?.full_name ?? null, avatar_url: profile?.avatar_url ?? null, role: member.role, joined_at: member.created_at, is_current_user: member.user_id === uid };
      }));
      setLeads((leadResult.data ?? []) as Lead[]);
      setDeals((dealResult.data ?? []) as Deal[]);
      setCustomers((customerResult.data ?? []) as Customer[]);
      setAuditLogs((auditResult.data ?? []) as AuditLog[]);
      if (activityResult.error) throw activityResult.error;
      if (targetResult.error) throw targetResult.error;
      setActivities((activityResult.data ?? []) as ActivityItem[]);
      const currentTarget = ((targetResult.data ?? []) as SalesTarget[])[0] ?? null;
      setSalesTarget(currentTarget);
      if (loadId !== workspaceLoadIdRef.current) return;
      setTargetAmount(String(currentTarget?.target_amount ?? 0));
    } catch (error) {
      if (loadId === workspaceLoadIdRef.current) notify(friendlyError(error));
    } finally {
      if (loadId === workspaceLoadIdRef.current) setLoading(false);
    }
  }, [supabase]);

  useEffect(() => {
    const params = new URLSearchParams(window.location.search);
    if (params.get("auth_error") === "confirmation") {
      notify("Email confirmation could not be completed. Open the newest confirmation email or request a new link, then try again.");
      window.history.replaceState({}, "", window.location.pathname);
    }
    let alive = true;
    supabase.auth.getUser().then(({ data, error }) => {
      if (!alive) return;
      if (error && error.name !== "AuthSessionMissingError") notify(error.message);
      setUser(data.user ? { id: data.user.id, email: data.user.email ?? undefined } : null);
      setAuthLoading(false);
      if (data.user) void loadWorkspace(data.user.id);
    }).catch((error: unknown) => {
      if (!alive) return;
      notify(friendlyError(error));
      setAuthLoading(false);
    });
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, session) => {
      if (!alive) return;
      const nextUser = session?.user ? { id: session.user.id, email: session.user.email ?? undefined } : null;
      setUser(nextUser);
      if (nextUser) void loadWorkspace(nextUser.id);
      else {
        workspaceLoadIdRef.current += 1;
        activeWorkspaceIdRef.current = null;
        setOrganization(null);
        setWorkspaces([]);
        setWorkspaceName("");
        setShowWorkspaceMenu(false);
        setIsCreatingWorkspace(false);
        setLeads([]); setDeals([]); setCustomers([]); setTeamMembers([]); setAuditLogs([]); setActivities([]); setSalesTarget(null);
      }
    });
    return () => { alive = false; subscription.unsubscribe(); };
  }, [supabase, loadWorkspace]);

  async function authenticate(event: FormEvent) {
    event.preventDefault();
    setLoading(true);
    try {
      if (mode === "recovery") {
        const { error } = await supabase.auth.resetPasswordForEmail(email.trim(), {
          redirectTo: `${window.location.origin}/auth/callback?next=/reset-password`,
        });
        if (error) throw error;
        notify("Password reset link sent. Check your email.");
        return;
      }
      if (mode === "signup") {
        const { data, error } = await supabase.auth.signUp({
          email: email.trim(), password,
          options: {
            data: { full_name: fullName.trim() },
            emailRedirectTo: `${window.location.origin}/auth/callback`,
          },
        });
        if (error) throw error;
        if (!data.session) notify("Account created. Check your email to confirm the address, then sign in.");
        else notify("Account created successfully.");
      } else {
        const { error } = await supabase.auth.signInWithPassword({ email: email.trim(), password });
        if (error) throw error;
      }
    } catch (error) { notify(friendlyError(error)); }
    finally { setLoading(false); }
  }

  async function createWorkspace(event: FormEvent) {
    event.preventDefault();
    if (!user) return;
    setLoading(true);
    try {
      const name = orgName.trim();
      const slug = name.toLowerCase().normalize("NFKD").replace(/[^a-z0-9]+/g, "-").replace(/(^-|-$)/g, "") + "-" + user.id.slice(0, 6);
      const { data, error } = await supabase.from("organizations").insert({ name, slug, created_by: user.id }).select("id").single();
      if (error) throw error;
      setIsCreatingWorkspace(false);
      setOrgName("");
      await loadWorkspace(user.id, data.id);
      notify("Workspace created.");
    } catch (error) { notify(friendlyError(error)); }
    finally { setLoading(false); }
  }

  async function addLead(event: FormEvent) {
    event.preventDefault();
    if (!organization || !user) return;
    setLoading(true);
    try {
      const values = {
        name: leadForm.name.trim(),
        company: leadForm.company.trim() || null,
        email: leadForm.email.trim() || null,
        estimated_value: Math.max(0, Number(leadForm.value) || 0),
      };
      const result = editingLead
        ? await supabase.from("leads").update(values).eq("id", editingLead.id).eq("organization_id", organization.id)
        : await supabase.from("leads").insert({ ...values, organization_id: organization.id, status: "new", created_by: user.id });
      if (result.error) throw result.error;
      setLeadForm({ name: "", company: "", email: "", value: "0" });
      setEditingLead(null);
      setShowModal(false);
      await loadWorkspace(user.id);
      notify(editingLead ? "Lead updated." : "Lead saved to Supabase.");
    } catch (error) { notify(friendlyError(error)); }
    finally { setLoading(false); }
  }

  async function addCustomer(event: FormEvent) {
    event.preventDefault();
    if (!organization || !user) return;
    setLoading(true);
    try {
      const values = {
        name: customerForm.name.trim(),
        company: customerForm.company.trim() || null,
        email: customerForm.email.trim() || null,
        phone: customerForm.phone.trim() || null,
        status: customerForm.status,
        notes: customerForm.notes.trim() || null,
      };
      const result = editingCustomer
        ? await supabase.from("customers").update(values).eq("id", editingCustomer.id).eq("organization_id", organization.id)
        : await supabase.from("customers").insert({ ...values, organization_id: organization.id, created_by: user.id });
      if (result.error) throw result.error;
      setCustomerForm({ name: "", company: "", email: "", phone: "", status: "active", notes: "" });
      setEditingCustomer(null);
      setShowCustomerModal(false);
      await loadWorkspace(user.id);
      notify(editingCustomer ? "Customer updated." : "Customer saved to Supabase.");
    } catch (error) { notify(friendlyError(error)); }
    finally { setLoading(false); }
  }

  async function addDeal(event: FormEvent) {
    event.preventDefault();
    if (!organization || !user) return;
    setLoading(true);
    try {
      const values = { title: dealForm.title.trim(), value: Math.max(0, Number(dealForm.value) || 0), stage: dealForm.stage, probability: Math.min(100, Math.max(0, Number(dealForm.probability) || 0)) };
      const result = editingDeal
        ? await supabase.from("deals").update(values).eq("id", editingDeal.id).eq("organization_id", organization.id)
        : await supabase.from("deals").insert({ ...values, organization_id: organization.id, created_by: user.id });
      if (result.error) throw result.error;
      setDealForm({ title: "", value: "0", stage: "qualification", probability: "20" });
      setEditingDeal(null);
      setShowDealModal(false);
      await loadWorkspace(user.id);
      notify(editingDeal ? "Deal updated." : "Deal saved to Supabase.");
    } catch (error) { notify(friendlyError(error)); }
    finally { setLoading(false); }
  }

  async function updateDealStage(id: string, stage: string) {
    if (!user || !organization) return;
    const probabilityByStage: Record<string, number> = { qualification: 20, proposal: 50, negotiation: 75, won: 100, lost: 0 };
    const { error } = await supabase.from("deals").update({ stage, probability: probabilityByStage[stage] }).eq("id", id).eq("organization_id", organization.id);
    if (error) notify(error.message);
    else { await loadWorkspace(user.id); notify("Deal stage updated."); }
  }

  async function updateCustomerStatus(id: string, status: Customer["status"]) {
    if (!user || !organization) return;
    const { error } = await supabase.from("customers").update({ status }).eq("id", id).eq("organization_id", organization.id);
    if (error) notify(error.message);
    else { await loadWorkspace(user.id); notify("Customer status updated."); }
  }

  async function updateLeadStatus(id: string, status: string) {
    if (!user || !organization) return;
    const { error } = await supabase.from("leads").update({ status }).eq("id", id).eq("organization_id", organization.id);
    if (error) notify(error.message);
    else { await loadWorkspace(user.id); notify("Lead status updated."); }
  }

  async function deleteRecord(table: "leads" | "deals" | "customers", id: string, label: string) {
    if (!user || !organization) return;
    if (!["owner", "admin", "manager"].includes(organization.role)) {
      notify("Only workspace managers can delete records.");
      return;
    }
    if (!window.confirm(`Delete this ${label}? This action cannot be undone.`)) return;
    setLoading(true);
    try {
      const { error } = await supabase.from(table).delete().eq("id", id).eq("organization_id", organization.id);
      if (error) throw error;
      await loadWorkspace(user.id);
      notify(`${label[0].toUpperCase() + label.slice(1)} deleted.`);
    } catch (error) {
      notify(friendlyError(error));
    } finally {
      setLoading(false);
    }
  }

  async function manageTeamMember(member: TeamMember, action: "role" | "remove", role?: string) {
    if (!user || !organization) return;
    if (member.is_current_user || member.role === "owner") {
      notify("The workspace owner and your own membership cannot be changed here.");
      return;
    }
    if (action === "remove" && !window.confirm(`Remove ${member.full_name || "this member"} from the workspace? Their account will remain active, but they will lose access to this workspace.`)) return;
    setLoading(true);
    try {
      const { error } = await supabase.rpc("manage_workspace_member", {
        p_membership_id: member.membership_id,
        p_action: action,
        p_role: action === "role" && role ? role as Database["public"]["Enums"]["member_role"] : undefined,
      });
      if (error) throw error;
      await loadWorkspace(user.id);
      notify(action === "remove" ? "Member access revoked." : "Member role updated.");
    } catch (error) {
      notify(friendlyError(error));
    } finally {
      setLoading(false);
    }
  }

  async function inviteTeamMember(event: FormEvent) {
    event.preventDefault();
    if (!organization || !["owner", "admin"].includes(organization.role)) return;
    const normalizedEmail = inviteEmail.trim().toLowerCase();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(normalizedEmail)) {
      notify("Enter a valid email address.");
      return;
    }
    setLoading(true);
    try {
      const { data, error } = await supabase.functions.invoke("invite-workspace-member", {
        body: { organization_id: organization.id, email: normalizedEmail, role: inviteRole },
      });
      if (error) throw error;
      if (data?.error) throw new Error(data.error);
      setInviteEmail("");
      await loadWorkspace(user!.id);
      notify("Invitation email sent. The account is added with email confirmation pending.");
    } catch (error) {
      notify(friendlyError(error));
    } finally {
      setLoading(false);
    }
  }

  async function saveSalesTarget(event: FormEvent) {
    event.preventDefault();
    if (!user || !organization) return;
    const amount = Number(targetAmount);
    if (!Number.isFinite(amount) || amount <= 0) { notify("Enter a target amount greater than zero."); return; }
    const now = new Date();
    const periodStart = dateKey(new Date(now.getFullYear(), now.getMonth(), 1));
    const periodEnd = dateKey(new Date(now.getFullYear(), now.getMonth() + 1, 0));
    setLoading(true);
    try {
      const payload = { organization_id: organization.id, user_id: null, period_start: periodStart, period_end: periodEnd, target_amount: amount };
      const result = salesTarget
        ? await supabase.from("sales_targets").update({ target_amount: amount }).eq("id", salesTarget.id).eq("organization_id", organization.id)
        : await supabase.from("sales_targets").insert(payload);
      if (result.error) throw result.error;
      await loadWorkspace(user.id);
      notify("Monthly sales target saved.");
    } catch (error) { notify(friendlyError(error)); }
    finally { setLoading(false); }
  }

  async function addActivity(event: FormEvent) {
    event.preventDefault();
    if (!user || !organization) return;
    const title = activityForm.title.trim();
    if (!title) { notify("Activity title is required."); return; }
    setLoading(true);
    try {
      const { error } = await supabase.from("activities").insert({
        organization_id: organization.id,
        type: activityForm.type,
        title,
        description: activityForm.description.trim() || null,
        due_at: activityForm.due_at ? new Date(activityForm.due_at).toISOString() : null,
        created_by: user.id,
      });
      if (error) throw error;
      setActivityForm({ title: "", type: "task", description: "", due_at: "" });
      await loadWorkspace(user.id);
      notify("Activity added.");
    } catch (error) { notify(friendlyError(error)); }
    finally { setLoading(false); }
  }

  async function toggleActivity(activity: ActivityItem) {
    if (!user || !organization) return;
    const completed = !activity.completed_at;
    const { error } = await supabase.from("activities").update({ completed_at: completed ? new Date().toISOString() : null }).eq("id", activity.id).eq("organization_id", organization.id);
    if (error) notify(friendlyError(error));
    else { await loadWorkspace(user.id); notify(completed ? "Activity completed." : "Activity reopened."); }
  }

  async function deleteActivity(id: string) {
    if (!user || !organization) return;
    if (!window.confirm("Delete this activity?")) return;
    const { error } = await supabase.from("activities").delete().eq("id", id).eq("organization_id", organization.id);
    if (error) notify(friendlyError(error));
    else { await loadWorkspace(user.id); notify("Activity deleted."); }
  }

  async function saveWorkspaceName(event: FormEvent) {
    event.preventDefault();
    if (!user || !organization) return;
    const name = workspaceName.trim();
    if (!name) { notify("Workspace name cannot be empty."); return; }
    if (!["owner", "admin"].includes(organization.role)) {
      notify("Only owners and admins can rename the workspace.");
      return;
    }
    setLoading(true);
    try {
      const { error } = await supabase.from("organizations").update({ name }).eq("id", organization.id);
      if (error) throw error;
      setOrganization({ ...organization, name });
      setWorkspaces((current) => current.map((workspace) => workspace.id === organization.id ? { ...workspace, name } : workspace));
      notify("Workspace name updated.");
    } catch (error) {
      notify(friendlyError(error));
    } finally {
      setLoading(false);
    }
  }

  async function signOut() {
    const { error } = await supabase.auth.signOut();
    if (error) notify(error.message);
  }

  const filtered = leads.filter((lead) => {
    const matches = [lead.name, lead.company ?? "", lead.email ?? ""].some((v) => v.toLowerCase().includes(query.toLowerCase()));
    return matches && (stageFilter === "all" || lead.status === stageFilter);
  });
  const revenue = deals.filter((d) => d.stage === "won").reduce((sum, d) => sum + Number(d.value), 0);
  const pipelineValue = deals.filter((d) => !["won", "lost"].includes(d.stage)).reduce((sum, d) => sum + Number(d.value), 0);
  const activeDeals = deals.filter((d) => !["won", "lost"].includes(d.stage)).length;
  const wonDeals = deals.filter((d) => d.stage === "won").length;
  const conversion = leads.length ? Math.round((leads.filter((l) => l.status === "converted").length / leads.length) * 1000) / 10 : 0;
  const qualifiedLeads = leads.filter((l) => l.status === "qualified").length;
  const lostDeals = deals.filter((d) => d.stage === "lost").length;
  const stageCounts = ["qualification", "proposal", "negotiation", "won", "lost"].map((stage) => ({ stage, count: deals.filter((d) => d.stage === stage).length, value: deals.filter((d) => d.stage === stage).reduce((sum, d) => sum + Number(d.value), 0) }));
  const filteredCustomers = customers.filter((customer) => [customer.name, customer.company ?? "", customer.email ?? "", customer.phone ?? ""].some((value) => value.toLowerCase().includes(query.toLowerCase())));

  if (authLoading) return <main className="auth-screen"><div className="auth-card"><div className="brand"><div className="brand-mark"><Activity size={19}/></div><span>nexus</span></div><p>Loading your secure workspace…</p></div></main>;

  if (!user) return <main className="auth-screen"><section className="auth-card">
    <div className="brand"><div className="brand-mark"><Activity size={19}/></div><span>nexus</span><span className="brand-tag">SALES INTELLIGENCE</span></div>
    <div className="eyebrow"><span className="live-dot"/> SECURE WORKSPACE ACCESS</div>
    <h1>{mode === "signin" ? "Welcome back" : mode === "signup" ? "Create your account" : "Reset your password"}</h1>
    <p>{mode === "recovery" ? "Enter your account email and we’ll send you a secure password reset link." : "Sign in to manage your sales pipeline and business relationships."}</p>
    <form onSubmit={authenticate} className="auth-form">
      {mode === "signup" && <label>Full name<input required value={fullName} onChange={e=>setFullName(e.target.value)} placeholder="Your name"/></label>}
      <label>Email address<input required type="email" autoComplete="email" value={email} onChange={e=>setEmail(e.target.value)} placeholder="you@company.com"/></label>
      {mode !== "recovery" && <label>Password<input required minLength={8} type="password" autoComplete={mode === "signin" ? "current-password" : "new-password"} value={password} onChange={e=>setPassword(e.target.value)} placeholder="At least 8 characters"/></label>}
      <button className="primary-button auth-submit" disabled={loading}>{loading ? "Please wait…" : mode === "signin" ? "Sign in" : mode === "signup" ? "Create account" : "Send reset link"}</button>
    </form>
    {mode === "signin" && <button type="button" className="auth-switch" onClick={()=>setMode("recovery")}>Forgot your password?</button>}
    <button type="button" className="auth-switch" onClick={()=>setMode(mode === "signin" ? "signup" : "signin")}>{mode === "signup" ? "Already registered? Sign in" : mode === "recovery" ? "Back to sign in" : "New to Nexus? Create an account"}</button>
    <small className="auth-foot">Your workspace data is protected by organization-level database policies.</small>
  </section>{notice && <div className="toast"><span>{notice}</span><button onClick={()=>setNotice("")}><X size={15}/></button></div>}</main>;

  if (!organization) return <main className="auth-screen"><section className="auth-card">
    <div className="brand"><div className="brand-mark"><Activity size={19}/></div><span>nexus</span></div>
    <div className="eyebrow"><span className="live-dot"/> WORKSPACE SETUP</div><h1>{isCreatingWorkspace ? "Create another workspace" : "Create your workspace"}</h1>
    <p>{isCreatingWorkspace ? "Keep this organization separate from your other workspaces." : "Your organization is the private home for your leads, deals, and team."}</p>
    <form onSubmit={createWorkspace} className="auth-form"><label>Workspace name<input required minLength={2} value={orgName} onChange={e=>setOrgName(e.target.value)} placeholder="e.g. Acme Sales"/></label><button className="primary-button auth-submit" disabled={loading}>{loading ? "Creating…" : "Create workspace"}</button></form>
    {isCreatingWorkspace && workspaces.length > 0 ? <button className="auth-switch" onClick={() => { setIsCreatingWorkspace(false); if (user) void loadWorkspace(user.id); }}>Back to current workspace</button> : <button className="auth-switch" onClick={signOut}>Sign out</button>}
  </section>{notice && <div className="toast"><span>{notice}</span><button onClick={()=>setNotice("")}><X size={15}/></button></div>}</main>;

  return <main className="app-shell">
    <aside className={`sidebar ${mobileNav ? "sidebar-open" : ""}`}>
      <div className="brand"><div className="brand-mark"><Activity size={19}/></div><span>nexus</span><span className="brand-tag">BETA</span></div>
      <div className="workspace-switch-wrap">
        <button type="button" className="workspace-switch" aria-label="Switch workspace" aria-expanded={showWorkspaceMenu} onClick={() => setShowWorkspaceMenu((open) => !open)}>
          <div className="workspace-avatar">{organization.name.slice(0,1).toUpperCase()}</div>
          <div><strong>{organization.name}</strong><small>{organization.role} workspace</small></div>
          <ChevronDown size={15}/>
        </button>
        {showWorkspaceMenu && <div className="workspace-menu" role="menu">
          {workspaces.map((workspace) => <button type="button" role="menuitem" key={workspace.id} aria-current={workspace.id === organization.id ? "true" : undefined} onClick={() => {
            setShowWorkspaceMenu(false);
            if (user && workspace.id !== organization.id) void loadWorkspace(user.id, workspace.id);
          }}>
            <span>{workspace.name}</span><small>{workspace.role}</small>
          </button>)}
          {workspaces.length > 0 && <button type="button" role="menuitem" className="workspace-menu-create" onClick={() => {
            setShowWorkspaceMenu(false);
            setIsCreatingWorkspace(true);
            setOrganization(null);
          }}>+ Create another workspace</button>}
        </div>}
      </div>
      <div className="nav-label">WORKSPACE</div><nav className="main-nav">
        {navItems.map(({label,icon:Icon})=><button key={label} className={activeNav===label?"nav-item active":"nav-item"} onClick={()=>{setActiveNav(label);setMobileNav(false);}}><Icon size={18}/><span>{label}</span>{label==="Leads"&&<em>{leads.length}</em>}</button>)}
      </nav>
      <div className="nav-label team-label">MANAGE</div><nav className="main-nav">
        <button className={activeNav==="Team"?"nav-item active":"nav-item"} onClick={()=>setActiveNav("Team")}><Users size={18}/><span>Team members</span></button>
        <button className={activeNav==="Activity"?"nav-item active":"nav-item"} onClick={()=>setActiveNav("Activity")}><Activity size={18}/><span>Activity log</span></button>
        <button className={activeNav==="Settings"?"nav-item active":"nav-item"} onClick={()=>setActiveNav("Settings")}><Settings2 size={18}/><span>Settings</span></button>
      </nav>
      <div className="sidebar-bottom"><div className="upgrade-card"><div className="upgrade-icon"><Sparkles size={16}/></div><strong>Make better decisions</strong><p>Turn your customer data into a repeatable growth system.</p><button onClick={()=>setActiveNav("Analytics")}>Explore insights <ArrowUpRight size={14}/></button></div><div className="profile-row"><div className="profile-avatar">{(user.email??"U").slice(0,1).toUpperCase()}</div><div><strong>{user.email}</strong><small>{organization.role}</small></div><button className="more-button" onClick={signOut} aria-label="Sign out"><LogOut size={17}/></button></div></div>
    </aside>
    {mobileNav&&<button className="mobile-scrim" aria-label="Close navigation" onClick={()=>setMobileNav(false)}/>}
    <section className="main-panel">
      <header className="topbar"><div className="topbar-left"><button className="icon-button mobile-menu" onClick={()=>setMobileNav(!mobileNav)} aria-label="Toggle navigation"><Menu size={19}/></button><span className="breadcrumb">{organization.name}</span><span className="crumb-slash">/</span><strong>{activeNav}</strong></div><div className="topbar-actions"><div className="search-box"><Search size={16}/><input aria-label="Search leads" placeholder={activeNav === "Customers" ? "Search customers…" : "Search leads…"} value={query} onChange={e=>setQuery(e.target.value)}/><kbd>⌘ K</kbd></div><button className="icon-button notification" aria-label="Notifications" onClick={()=>notify("You're all caught up.")}><Bell size={18}/></button><div className="top-avatar">{(user.email??"U").slice(0,1).toUpperCase()}</div></div></header>
      <div className="content-wrap">
        <div className="welcome-row"><div><div className="eyebrow"><span className="live-dot"/> LIVE WORKSPACE DATA</div><h1>{activeNav==="Overview"?"Sales overview":activeNav}</h1><p>Business performance based on your saved records.</p></div><div className="date-pill"><CalendarDays size={16}/>{new Date().toLocaleDateString("id-ID",{day:"numeric",month:"short",year:"numeric"})}</div></div>
        <div className="toolbar"><div className="period-tabs"><span className="selected" style={{display:"inline-block"}}>Workspace records</span></div><div className="toolbar-actions">{["Overview","Leads","Pipeline","Customers"].includes(activeNav)&&<button className="secondary-button" onClick={exportCsv}><Download size={15}/> Export CSV</button>}{(activeNav==="Overview"||activeNav==="Leads")&&<button className="primary-button" onClick={()=>setShowModal(true)}><Plus size={16}/> Add lead</button>}{activeNav==="Pipeline"&&<button className="primary-button" onClick={()=>setShowDealModal(true)}><Plus size={16}/> Add deal</button>}{activeNav==="Customers"&&<button className="primary-button" onClick={()=>setShowCustomerModal(true)}><Plus size={16}/> Add customer</button>}</div></div>
        <section className="metrics-grid">
          <article className="metric-card"><div className="metric-top"><span>Closed revenue</span><span className="metric-icon purple"><TrendingUp size={17}/></span></div><div className="metric-value">{money(revenue)}</div><div className="metric-foot"><span className="trend positive"><ArrowUpRight size={14}/>{wonDeals} won</span><span>from saved deals</span></div></article>
          <article className="metric-card"><div className="metric-top"><span>Active deals</span><span className="metric-icon blue"><BriefcaseBusiness size={17}/></span></div><div className="metric-value">{activeDeals}</div><div className="metric-foot"><span>{money(pipelineValue)}</span><span>open pipeline value</span></div></article>
          <article className="metric-card"><div className="metric-top"><span>Total leads</span><span className="metric-icon orange"><Users size={17}/></span></div><div className="metric-value">{leads.length}</div><div className="metric-foot"><span>{leads.filter(l=>l.status==="new").length} new</span><span>saved in workspace</span></div></article>
          <article className="metric-card"><div className="metric-top"><span>Lead conversion</span><span className="metric-icon green"><Target size={17}/></span></div><div className="metric-value">{conversion}%</div><div className="metric-foot"><span>{leads.filter(l=>l.status==="converted").length} converted</span><span>of all leads</span></div></article>
        </section>
        {activeNav==="Overview"&&<section className="dashboard-grid">
          <article className="panel revenue-panel"><div className="panel-heading"><div><h2>Pipeline snapshot</h2><p>Value currently open across all deal stages.</p></div><button className="select-button" onClick={()=>setActiveNav("Pipeline")}>View pipeline <ArrowUpRight size={14}/></button></div><div className="revenue-summary"><strong>{money(pipelineValue)}</strong><span className="trend positive">{activeDeals} active</span></div><div className="stage-list">{["qualification","proposal","negotiation","won","lost"].map(stage=>{const items=deals.filter(d=>d.stage===stage);const total=items.reduce((s,d)=>s+Number(d.value),0);return <div className="stage-row" key={stage}><span className="stage-dot stage-purple"/><span style={{textTransform:"capitalize"}}>{stage}</span><strong>{money(total)}</strong><small>{items.length}</small></div>})}</div></article>
          <article className="panel pipeline-panel"><div className="panel-heading"><div><h2>Lead status</h2><p>Distribution of saved opportunities.</p></div><MoreHorizontal size={19}/></div><div className="pipeline-total"><strong>{leads.length}</strong><span>total leads</span></div><div className="stage-list">{["new","contacted","qualified","unqualified","converted"].map(status=><div className="stage-row" key={status}><span className="stage-dot stage-blue"/><span style={{textTransform:"capitalize"}}>{status}</span><strong>{leads.filter(l=>l.status===status).length}</strong></div>)}</div></article>
        </section>}
        {(activeNav==="Overview"||activeNav==="Leads")&&<section className="panel leads-panel"><div className="panel-heading leads-heading"><div><h2>{activeNav==="Overview"?"Recent leads":"All leads"}</h2><p>Lead records saved in your organization database.</p></div><button className="text-button" onClick={()=>setShowModal(true)}><Plus size={14}/> Add lead</button></div>
          <div className="table-toolbar"><div className="table-search"><Search size={15}/><input placeholder="Search leads…" value={query} onChange={e=>setQuery(e.target.value)}/></div><label className="filter-select"><Filter size={14}/><select value={stageFilter} onChange={e=>setStageFilter(e.target.value)}><option value="all">All statuses</option>{["new","contacted","qualified","unqualified","converted"].map(s=><option key={s} value={s}>{s}</option>)}</select></label></div>
          <div className="table-scroll"><table><thead><tr><th>LEAD</th><th>COMPANY</th><th>EST. VALUE</th><th>STATUS</th><th>CREATED</th><th>ACTIONS</th></tr></thead><tbody>{filtered.map(lead=><tr key={lead.id}><td><div className="lead-person"><span className="lead-avatar lavender">{lead.name.split(" ").map(x=>x[0]).slice(0,2).join("").toUpperCase()}</span><span><strong>{lead.name}</strong><small>{lead.email??"No email"}</small></span></div></td><td>{lead.company??"—"}</td><td className="value-cell">{money(Number(lead.estimated_value))}</td><td><select className="inline-status" value={lead.status} onChange={e=>void updateLeadStatus(lead.id,e.target.value)}>{["new","contacted","qualified","unqualified","converted"].map(s=><option key={s}>{s}</option>)}</select></td><td>{new Date(lead.created_at).toLocaleDateString("id-ID")}</td><td><button className="icon-button" disabled={loading} aria-label={`Edit lead ${lead.name}`} title="Edit lead" onClick={()=>{setEditingLead(lead);setLeadForm({name:lead.name,company:lead.company??"",email:lead.email??"",value:String(lead.estimated_value)});setShowModal(true);}}><Pencil size={14}/></button><button className="icon-button" disabled={loading || !["owner","admin","manager"].includes(organization.role)} aria-label={`Delete lead ${lead.name}`} title="Delete lead" onClick={()=>void deleteRecord("leads",lead.id,"lead")}><Trash2 size={14}/></button></td></tr>)}</tbody></table>{filtered.length===0&&<div className="empty-state">{loading?"Loading records…":"No leads yet. Add your first lead to get started."}</div>}</div><div className="table-footer"><span>Showing <strong>{filtered.length}</strong> of <strong>{leads.length}</strong> records</span><span className="demo-note"><Zap size={13}/> Live database</span></div>
        </section>}
        {activeNav==="Pipeline"&&<section className="panel leads-panel"><div className="panel-heading"><div><h2>Sales pipeline</h2><p>Deals stored in your organization.</p></div></div><div className="stage-list" style={{padding:"20px 0"}}>{deals.map(d=><div className="stage-row" key={d.id}><span className="stage-dot stage-purple"/><span>{d.title}</span><strong>{money(Number(d.value))}</strong><small>{d.probability}%</small><select className="inline-status" value={d.stage} onChange={e=>void updateDealStage(d.id,e.target.value)}>{["qualification","proposal","negotiation","won","lost"].map(stage=><option key={stage} value={stage}>{stage}</option>)}</select><button className="icon-button" disabled={loading} aria-label={`Edit deal ${d.title}`} title="Edit deal" onClick={()=>{setEditingDeal(d);setDealForm({title:d.title,value:String(d.value),stage:d.stage,probability:String(d.probability)});setShowDealModal(true);}}><Pencil size={14}/></button><button className="icon-button" disabled={loading || !["owner","admin","manager"].includes(organization.role)} aria-label={`Delete deal ${d.title}`} title="Delete deal" onClick={()=>void deleteRecord("deals",d.id,"deal")}><Trash2 size={14}/></button></div>)}{!deals.length&&<div className="empty-state">No deals yet. Create your first deal to build the pipeline.</div>}</div></section>}
        {activeNav==="Customers"&&<section className="panel leads-panel"><div className="panel-heading leads-heading"><div><h2>Customer directory</h2><p>Manage customer relationships in this workspace.</p></div><button className="primary-button" onClick={()=>setShowCustomerModal(true)}><Plus size={15}/> Add customer</button></div><div className="table-scroll"><table><thead><tr><th>CUSTOMER</th><th>COMPANY</th><th>CONTACT</th><th>STATUS</th><th>ADDED</th><th>ACTIONS</th></tr></thead><tbody>{filteredCustomers.map(customer=><tr key={customer.id}><td><div className="lead-person"><span className="lead-avatar lavender">{customer.name.split(" ").map(x=>x[0]).slice(0,2).join("").toUpperCase()}</span><span><strong>{customer.name}</strong><small>{customer.notes || "Customer record"}</small></span></div></td><td>{customer.company || "—"}</td><td><span>{customer.email || "—"}</span><small style={{display:"block"}}>{customer.phone || ""}</small></td><td><select aria-label={`Status for ${customer.name}`} value={customer.status} onChange={e=>updateCustomerStatus(customer.id,e.target.value as Customer["status"])}><option value="active">Active</option><option value="prospect">Prospect</option><option value="inactive">Inactive</option></select></td><td>{new Date(customer.created_at).toLocaleDateString("id-ID")}</td><td><button className="icon-button" disabled={loading} aria-label={`Edit customer ${customer.name}`} title="Edit customer" onClick={()=>{setEditingCustomer(customer);setCustomerForm({name:customer.name,company:customer.company??"",email:customer.email??"",phone:customer.phone??"",status:customer.status,notes:customer.notes??""});setShowCustomerModal(true);}}><Pencil size={14}/></button><button className="icon-button" disabled={loading || !["owner","admin","manager"].includes(organization.role)} aria-label={`Delete customer ${customer.name}`} title="Delete customer" onClick={()=>void deleteRecord("customers",customer.id,"customer")}><Trash2 size={14}/></button></td></tr>)}</tbody></table>{customers.length===0&&<div className="empty-state">No customers yet. Add your first customer to start building the directory.</div>}{customers.length>0&&filteredCustomers.length===0&&<div className="empty-state">No customers match your search.</div>}</div><div className="table-footer"><span><strong>{filteredCustomers.length}</strong> of {customers.length} customers</span><span className="demo-note"><Zap size={13}/> Live database</span></div></section>}
        {activeNav==="Analytics"&&<><section className="metrics-grid"><article className="metric-card"><span>Total leads</span><strong>{leads.length}</strong><small>All recorded opportunities</small></article><article className="metric-card"><span>Qualified leads</span><strong>{qualifiedLeads}</strong><small>{leads.length?Math.round(qualifiedLeads/leads.length*100):0}% of all leads</small></article><article className="metric-card"><span>Won deals</span><strong>{wonDeals}</strong><small>{lostDeals} lost deals</small></article><article className="metric-card"><span>Won revenue</span><strong>{money(revenue)}</strong><small>Closed-won value</small></article></section><section className="panel"><div className="panel-heading"><div><h2>Pipeline breakdown</h2><p>Current distribution based on saved deals.</p></div></div><div style={{display:"grid",gap:18,padding:"8px 0"}}>{stageCounts.map(item=><div key={item.stage} style={{display:"grid",gap:7}}><div style={{display:"flex",justifyContent:"space-between",gap:12,flexWrap:"wrap"}}><strong style={{textTransform:"capitalize"}}>{item.stage}</strong><span>{item.count} deals · {money(item.value)}</span></div><div style={{height:9,background:"var(--surface-muted, #edf0f5)",borderRadius:20,overflow:"hidden"}}><div style={{height:"100%",width:`${deals.length?item.count/deals.length*100:0}%`,background:"var(--accent, #7665e8)",borderRadius:20}}/></div></div>)}</div><div className="table-footer"><span>Conversion rate: <strong>{conversion}%</strong></span><span>Active pipeline: <strong>{money(pipelineValue)}</strong></span></div></section><section className="panel"><div className="panel-heading"><div><h2>Monthly sales target</h2><p>Set a workspace revenue target for this calendar month.</p></div><span className="date-pill">{salesTarget?`${Math.round(Number(revenue)/Math.max(1,Number(salesTarget.target_amount))*100)}% achieved`:"Not set"}</span></div><form onSubmit={saveSalesTarget} style={{display:"flex",gap:10,flexWrap:"wrap",alignItems:"end",marginTop:14}}><label style={{display:"grid",gap:6,flex:"1 1 220px"}}>Target amount (IDR)<input type="number" min="1" step="1000" value={targetAmount} onChange={e=>setTargetAmount(e.target.value)} required disabled={!["owner","admin","manager"].includes(organization.role)}/></label><button type="submit" className="primary-button" disabled={loading||!["owner","admin","manager"].includes(organization.role)}>Save target</button></form>{salesTarget&&<div style={{marginTop:16}}><div style={{display:"flex",justifyContent:"space-between",gap:10}}><span>{money(Number(revenue))} won</span><strong>{money(Number(salesTarget.target_amount))}</strong></div><div style={{height:9,background:"var(--surface-muted, #edf0f5)",borderRadius:20,overflow:"hidden",marginTop:8}}><div style={{height:"100%",width:`${Math.min(100,Number(revenue)/Math.max(1,Number(salesTarget.target_amount))*100)}%`,background:"var(--accent, #7665e8)"}}/></div></div>}</section></>}
        <>{activeNav==="Tasks"&&<><section className="panel"><div className="panel-heading"><div><h2>Activities & tasks</h2><p>Track follow-ups and keep sales work moving.</p></div><span className="date-pill">{activities.filter(item=>!item.completed_at).length} open</span></div><form onSubmit={addActivity} style={{display:"grid",gridTemplateColumns:"repeat(auto-fit,minmax(160px,1fr))",gap:10,margin:"16px 0"}}><label style={{display:"grid",gap:5}}>Activity title<input value={activityForm.title} onChange={e=>setActivityForm({...activityForm,title:e.target.value})} placeholder="Call prospective customer" required maxLength={120}/></label><label style={{display:"grid",gap:5}}>Type<select value={activityForm.type} onChange={e=>setActivityForm({...activityForm,type:e.target.value})}><option value="task">Task</option><option value="call">Call</option><option value="meeting">Meeting</option><option value="email">Email</option><option value="note">Note</option></select></label><label style={{display:"grid",gap:5}}>Due date<input type="datetime-local" value={activityForm.due_at} onChange={e=>setActivityForm({...activityForm,due_at:e.target.value})}/></label><label style={{display:"grid",gap:5}}>Description<input value={activityForm.description} onChange={e=>setActivityForm({...activityForm,description:e.target.value})} placeholder="Optional details"/></label><div style={{display:"flex",alignItems:"end"}}><button type="submit" className="primary-button" disabled={loading || !["owner","admin","manager","sales"].includes(organization.role)}>Add activity</button></div></form><div className="table-scroll"><table><thead><tr><th>ACTIVITY</th><th>TYPE</th><th>DUE</th><th>STATUS</th><th>ACTIONS</th></tr></thead><tbody>{activities.map(item=><tr key={item.id}><td><strong>{item.title}</strong>{item.description&&<small style={{display:"block",color:"var(--muted)"}}>{item.description}</small>}</td><td style={{textTransform:"capitalize"}}>{item.type}</td><td>{item.due_at?new Date(item.due_at).toLocaleString("id-ID"):"—"}</td><td><span className={item.completed_at?"status-pill active":"status-pill pending"}>{item.completed_at?"Completed":"Open"}</span></td><td><button className="secondary-button" onClick={()=>void toggleActivity(item)} disabled={loading || !["owner","admin","manager","sales"].includes(organization.role)}>{item.completed_at?"Reopen":"Complete"}</button> <button className="icon-button" title="Delete activity" aria-label={`Delete ${item.title}`} onClick={()=>void deleteActivity(item.id)} disabled={loading || !["owner","admin","manager"].includes(organization.role)}><Trash2 size={14}/></button></td></tr>)}</tbody></table>{activities.length===0&&<div className="empty-state">No activities yet. Add your first follow-up above.</div>}</div><div className="table-footer"><span>{activities.length} activities</span><span className="demo-note"><Zap size={13}/> Live database</span></div></section></>}</>{activeNav==="Team"&&<section className="panel"><div className="panel-heading"><div><h2>Workspace team</h2><p>Invite people by email, manage roles and revoke workspace access.</p></div><span className="date-pill">{teamMembers.length} members</span></div>{["owner","admin"].includes(organization.role)&&<form onSubmit={inviteTeamMember} style={{display:"flex",gap:10,flexWrap:"wrap",alignItems:"end",padding:"16px 0",borderBottom:"1px solid var(--line)"}}><label style={{display:"grid",gap:6,flex:"1 1 220px"}}>Invite by email<input type="email" value={inviteEmail} onChange={e=>setInviteEmail(e.target.value)} placeholder="name@example.com" required disabled={loading}/></label><label style={{display:"grid",gap:6,minWidth:130}}>Workspace role<select value={inviteRole} onChange={e=>setInviteRole(e.target.value)} disabled={loading}>{(organization.role==="owner"?["admin","manager","sales","viewer"]:["manager","sales","viewer"]).map(role=><option key={role} value={role}>{role[0].toUpperCase()+role.slice(1)}</option>)}</select></label><button type="submit" className="primary-button" disabled={loading||!inviteEmail.trim()}><Plus size={15}/> Send invitation</button></form>}<div className="table-scroll"><table><thead><tr><th>MEMBER</th><th>ROLE</th><th>JOINED</th><th>ACCESS CONTROL</th></tr></thead><tbody>{teamMembers.map(member=><tr key={member.membership_id}><td><div className="lead-person"><span className="lead-avatar lavender">{(member.full_name||"M").split(" ").map(part=>part[0]).slice(0,2).join("").toUpperCase()}</span><span><strong>{member.full_name||"Unnamed member"}{member.is_current_user?" (You)":""}</strong><small>{member.id.slice(0,8)}…</small></span></div></td><td>{member.role==="owner"?<strong>Owner</strong>:<select aria-label={`Role for ${member.full_name||"member"}`} value={member.role} disabled={loading||member.is_current_user||!["owner","admin"].includes(organization.role)||(organization.role==="admin"&&member.role==="admin")} onChange={e=>void manageTeamMember(member,"role",e.target.value)}>{(organization.role==="owner"?["admin","manager","sales","viewer"]:["manager","sales","viewer"]).map(role=><option key={role} value={role}>{role[0].toUpperCase()+role.slice(1)}</option>)}</select>}</td><td>{new Date(member.joined_at).toLocaleDateString("id-ID",{day:"numeric",month:"short",year:"numeric"})}</td><td>{member.role==="owner"||member.is_current_user?<span className="status-pill active">{member.role==="owner"?"Protected owner":"Your account"}</span>:<button className="secondary-button" disabled={loading||!["owner","admin"].includes(organization.role)||(organization.role==="admin"&&member.role==="admin")} onClick={()=>void manageTeamMember(member,"remove")}>Remove access</button>}</td></tr>)}</tbody></table>{teamMembers.length===0&&<div className="empty-state">No workspace members were found.</div>}</div><div className="table-footer"><span>Only owners/admins can manage members. Owner access is protected.</span><span className="demo-note"><Zap size={13}/> Live database</span></div></section>}
        {activeNav==="Activity"&&<section className="panel"><div className="panel-heading"><div><h2>Activity log</h2><p>Recent changes to leads, deals and customers. Visible to workspace owners and admins.</p></div><span className="date-pill">{auditLogs.length} events</span></div><div className="table-scroll"><table><thead><tr><th>ACTION</th><th>RECORD TYPE</th><th>RECORD ID</th><th>WHEN</th></tr></thead><tbody>{auditLogs.map(log=><tr key={log.id}><td><span className="status-pill active" style={{textTransform:"capitalize"}}>{log.action}</span></td><td style={{textTransform:"capitalize"}}>{log.entity_type}</td><td><code>{log.entity_id?log.entity_id.slice(0,8)+"…":"—"}</code></td><td>{new Date(log.created_at).toLocaleString("id-ID")}</td></tr>)}</tbody></table>{auditLogs.length===0&&<div className="empty-state">No visible activity yet. Only workspace owners and admins can read this log.</div>}</div><div className="table-footer"><span>Latest 100 events</span><span className="demo-note"><Zap size={13}/> Database audit trail</span></div></section>}
        {activeNav==="Settings"&&<section className="panel"><div className="panel-heading"><div><h2>Workspace settings</h2><p>Manage the workspace identity and your active session.</p></div><span className="date-pill" style={{textTransform:"capitalize"}}>{organization.role}</span></div><form onSubmit={saveWorkspaceName} style={{display:"grid",gap:12,maxWidth:480,marginTop:18}}><label style={{display:"grid",gap:6}}>Workspace name<input value={workspaceName} onChange={e=>setWorkspaceName(e.target.value)} maxLength={80} required disabled={!["owner","admin"].includes(organization.role)} /></label><button type="submit" className="primary-button" disabled={loading || !["owner","admin"].includes(organization.role)}>Save workspace name</button></form><div style={{borderTop:"1px solid var(--line)",marginTop:22,paddingTop:18}}><p>Workspace ID: <code>{organization.id}</code></p><p>Signed in as {user.email}</p><p>Role: <strong style={{textTransform:"capitalize"}}>{organization.role}</strong></p><button className="secondary-button" onClick={signOut}><LogOut size={15}/> Sign out</button></div></section>}
        <footer className="page-footer"><span>© 2026 Nexus Intelligence</span><span><span className="footer-dot"/> Supabase connected</span></footer>
      </div>
    </section>
    {showCustomerModal&&<div className="modal-backdrop" onMouseDown={e=>{if(e.target===e.currentTarget){setShowCustomerModal(false);setEditingCustomer(null);}}}><section className="modal"><div className="modal-head"><div><span className="modal-kicker">CUSTOMER RELATIONSHIP</span><h2>{editingCustomer?"Edit customer":"Add a customer"}</h2><p>Save contact details to your organization.</p></div><button className="icon-button" onClick={()=>{setShowCustomerModal(false);setEditingCustomer(null);}} aria-label="Close"><X size={18}/></button></div><form onSubmit={addCustomer}><label>Customer name<input required value={customerForm.name} onChange={e=>setCustomerForm({...customerForm,name:e.target.value})} placeholder="e.g. Jordan Lee"/></label><label>Company<input value={customerForm.company} onChange={e=>setCustomerForm({...customerForm,company:e.target.value})} placeholder="Company name"/></label><label>Email address<input type="email" value={customerForm.email} onChange={e=>setCustomerForm({...customerForm,email:e.target.value})} placeholder="jordan@company.com"/></label><label>Phone<input value={customerForm.phone} onChange={e=>setCustomerForm({...customerForm,phone:e.target.value})} placeholder="+62 ..."/></label><label>Status<select value={customerForm.status} onChange={e=>setCustomerForm({...customerForm,status:e.target.value as Customer["status"]})}><option value="active">Active</option><option value="prospect">Prospect</option><option value="inactive">Inactive</option></select></label><label>Notes<textarea value={customerForm.notes} onChange={e=>setCustomerForm({...customerForm,notes:e.target.value})} placeholder="Context, preferences, or follow-up notes"/></label><div className="modal-actions"><button type="button" className="secondary-button" onClick={()=>{setShowCustomerModal(false);setEditingCustomer(null);}}>Cancel</button><button type="submit" className="primary-button" disabled={loading}><Plus size={15}/>{loading?"Saving…":editingCustomer?"Save changes":"Save customer"}</button></div></form></section></div>}
    {showDealModal&&<div className="modal-backdrop" onMouseDown={e=>{if(e.target===e.currentTarget){setShowDealModal(false);setEditingDeal(null);}}}><section className="modal"><div className="modal-head"><div><span className="modal-kicker">SALES PIPELINE</span><h2>{editingDeal?"Edit deal":"Create a deal"}</h2><p>Save a new opportunity to your workspace.</p></div><button className="icon-button" onClick={()=>{setShowDealModal(false);setEditingDeal(null);}} aria-label="Close"><X size={18}/></button></div><form onSubmit={addDeal}><label>Deal title<input required value={dealForm.title} onChange={e=>setDealForm({...dealForm,title:e.target.value})} placeholder="e.g. Annual software contract"/></label><label>Deal value (IDR)<input required type="number" min="0" value={dealForm.value} onChange={e=>setDealForm({...dealForm,value:e.target.value})}/></label><label>Stage<select value={dealForm.stage} onChange={e=>setDealForm({...dealForm,stage:e.target.value})}>{["qualification","proposal","negotiation","won","lost"].map(stage=><option key={stage}>{stage}</option>)}</select></label><label>Probability (%)<input type="number" min="0" max="100" value={dealForm.probability} onChange={e=>setDealForm({...dealForm,probability:e.target.value})}/></label><div className="modal-actions"><button type="button" className="secondary-button" onClick={()=>{setShowDealModal(false);setEditingDeal(null);}}>Cancel</button><button type="submit" className="primary-button" disabled={loading}><Plus size={15}/>{loading?"Saving…":editingDeal?"Save changes":"Save deal"}</button></div></form></section></div>}
    {showModal&&<div className="modal-backdrop" onMouseDown={e=>{if(e.target===e.currentTarget){setShowModal(false);setEditingLead(null);}}}><section className="modal"><div className="modal-head"><div><span className="modal-kicker">NEW OPPORTUNITY</span><h2>{editingLead?"Edit lead":"Add a lead"}</h2><p>This record will be saved to your workspace database.</p></div><button className="icon-button" onClick={()=>{setShowModal(false);setEditingLead(null);}} aria-label="Close"><X size={18}/></button></div><form onSubmit={addLead}><label>Contact name<input required value={leadForm.name} onChange={e=>setLeadForm({...leadForm,name:e.target.value})} placeholder="e.g. Alex Morgan"/></label><label>Company<input value={leadForm.company} onChange={e=>setLeadForm({...leadForm,company:e.target.value})} placeholder="Company name"/></label><label>Email address<input type="email" value={leadForm.email} onChange={e=>setLeadForm({...leadForm,email:e.target.value})} placeholder="alex@company.com"/></label><label>Estimated value (IDR)<input type="number" min="0" value={leadForm.value} onChange={e=>setLeadForm({...leadForm,value:e.target.value})} placeholder="5000"/></label><div className="modal-actions"><button type="button" className="secondary-button" onClick={()=>{setShowModal(false);setEditingLead(null);}}>Cancel</button><button type="submit" className="primary-button" disabled={loading}><Plus size={15}/>{loading?"Saving…":editingLead?"Save changes":"Save lead"}</button></div></form></section></div>}
    {notice&&<div className="toast"><span>{notice}</span><button onClick={()=>setNotice("")} aria-label="Dismiss"><X size={15}/></button></div>}
  </main>;
}