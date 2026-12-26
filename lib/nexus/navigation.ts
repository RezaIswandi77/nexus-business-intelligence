import {
  BriefcaseBusiness,
  CalendarDays,
  FolderKanban,
  LayoutDashboard,
  Target,
  TrendingUp,
  Users,
} from "lucide-react";
import type { View } from "@/types/nexus";

export const navItems: { label: View; icon: typeof LayoutDashboard }[] = [
  { label: "Overview", icon: LayoutDashboard },
  { label: "Leads", icon: Users },
  { label: "Pipeline", icon: TrendingUp },
  { label: "Customers", icon: BriefcaseBusiness },
  { label: "Projects", icon: FolderKanban },
  { label: "Analytics", icon: Target },
  { label: "Tasks", icon: CalendarDays },
];
