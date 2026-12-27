import type { SupabaseClient } from "@supabase/supabase-js";
import { fetchAllPages } from "@/lib/supabase/pagination";
import type { Database } from "@/types/database";
import type { AuditLog, Customer, Deal, Lead, SalesTarget, TeamMember } from "@/types/nexus";

type CrmClient = SupabaseClient<Database>;

export async function getCrmWorkspaceData(
  supabase: CrmClient,
  organizationId: string,
  userId: string,
  periodStart: string,
  periodEnd: string,
): Promise<{
  leads: Lead[];
  deals: Deal[];
  customers: Customer[];
  teamMembers: TeamMember[];
  auditLogs: AuditLog[];
  salesTarget: SalesTarget | null;
}> {
  const [leads, deals, customers, memberships, auditResult, targetResult] = await Promise.all([
    fetchAllPages((from, to) => supabase.from("leads")
      .select("id,name,company,email,estimated_value,status,created_at")
      .eq("organization_id", organizationId)
      .order("created_at", { ascending: false })
      .order("id", { ascending: true })
      .range(from, to)),
    fetchAllPages((from, to) => supabase.from("deals")
      .select("id,title,value,stage,probability")
      .eq("organization_id", organizationId)
      .order("created_at", { ascending: false })
      .order("id", { ascending: true })
      .range(from, to)),
    fetchAllPages((from, to) => supabase.from("customers")
      .select("id,name,email,phone,company,status,notes,created_at")
      .eq("organization_id", organizationId)
      .order("created_at", { ascending: false })
      .order("id", { ascending: true })
      .range(from, to)),
    fetchAllPages((from, to) => supabase.from("memberships")
      .select("id,user_id,role,created_at")
      .eq("organization_id", organizationId)
      .order("created_at", { ascending: true })
      .order("id", { ascending: true })
      .range(from, to)),
    supabase.from("audit_logs")
      .select("id,action,entity_type,entity_id,created_at")
      .eq("organization_id", organizationId)
      .order("created_at", { ascending: false })
      .limit(100),
    supabase.from("sales_targets")
      .select("id,target_amount,period_start,period_end")
      .eq("organization_id", organizationId)
      .eq("period_start", periodStart)
      .eq("period_end", periodEnd)
      .order("created_at", { ascending: false })
      .limit(1),
  ]);

  if (auditResult.error) throw auditResult.error;
  if (targetResult.error) throw targetResult.error;

  const memberIds = memberships.map((member) => member.user_id);
  const profiles = memberIds.length
    ? await fetchAllPages((from, to) => supabase.from("profiles")
      .select("id,full_name,avatar_url")
      .in("id", memberIds)
      .order("id", { ascending: true })
      .range(from, to))
    : [];
  const profileById = new Map(profiles.map((profile) => [profile.id, profile]));

  const teamMembers: TeamMember[] = memberships.map((member) => {
    const profile = profileById.get(member.user_id);
    return {
      id: member.user_id,
      membership_id: member.id,
      full_name: profile?.full_name ?? null,
      avatar_url: profile?.avatar_url ?? null,
      role: member.role,
      joined_at: member.created_at,
      is_current_user: member.user_id === userId,
    };
  });

  return {
    leads: leads as Lead[],
    deals: deals as Deal[],
    customers: customers as Customer[],
    teamMembers,
    auditLogs: (auditResult.data ?? []) as AuditLog[],
    salesTarget: ((targetResult.data ?? []) as SalesTarget[])[0] ?? null,
  };
}
