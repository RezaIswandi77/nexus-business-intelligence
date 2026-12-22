"use client";

import { useMemo, useState } from "react";
import {
  Activity, ArrowDownRight, ArrowUpRight, Bell, BriefcaseBusiness, CalendarDays,
  ChevronDown, CircleHelp, Command, Download, Filter, LayoutDashboard, LifeBuoy,
  Menu, MoreHorizontal, Plus, Search, Settings2, Sparkles, Target, TrendingUp,
  Users, X, Zap
} from "lucide-react";

type Lead = { id: number; name: string; company: string; email: string; value: number; stage: string; owner: string; initials: string; color: string };

const initialLeads: Lead[] = [
  { id: 1, name: "Olivia Rhye", company: "Layers", email: "olivia@layers.com", value: 12500, stage: "Negotiation", owner: "JR", initials: "OR", color: "lavender" },
  { id: 2, name: "Phoenix Baker", company: "Catalog", email: "phoenix@catalog.com", value: 8400, stage: "Qualified", owner: "AM", initials: "PB", color: "peach" },
  { id: 3, name: "Lana Steiner", company: "Circooles", email: "lana@circooles.com", value: 6200, stage: "Proposal", owner: "JR", initials: "LS", color: "mint" },
  { id: 4, name: "Demi Wilkinson", company: "Command+R", email: "demi@commandr.com", value: 4800, stage: "New", owner: "SK", initials: "DW", color: "blue" },
  { id: 5, name: "Candice Wu", company: "Sisyphus", email: "candice@sisyphus.com", value: 3900, stage: "Qualified", owner: "AM", initials: "CW", color: "rose" },
];

const money = (value: number) => new Intl.NumberFormat("en-US", { style: "currency", currency: "USD", maximumFractionDigits: 0 }).format(value);
const stages = ["New", "Qualified", "Proposal", "Negotiation", "Won"];

export default function Dashboard() {
  const [leads, setLeads] = useState(initialLeads);
  const [activeNav, setActiveNav] = useState("Overview");
  const [query, setQuery] = useState("");
  const [stageFilter, setStageFilter] = useState("All stages");
  const [showModal, setShowModal] = useState(false);
  const [mobileNav, setMobileNav] = useState(false);
  const [notice, setNotice] = useState("");
  const [form, setForm] = useState({ name: "", company: "", email: "", value: "" });

  const filtered = useMemo(() => leads.filter((lead) => {
    const matchesQuery = [lead.name, lead.company, lead.email].some((v) => v.toLowerCase().includes(query.toLowerCase()));
    return matchesQuery && (stageFilter === "All stages" || lead.stage === stageFilter);
  }), [leads, query, stageFilter]);

  function addLead(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const name = form.name.trim();
    const company = form.company.trim();
    if (!name || !company) return;
    setLeads((current) => [{ id: Date.now(), name, company, email: form.email.trim(), value: Number(form.value) || 0, stage: "New", owner: "You", initials: name.split(" ").map((part) => part[0]).slice(0, 2).join("").toUpperCase(), color: "blue" }, ...current]);
    setForm({ name: "", company: "", email: "", value: "" });
    setShowModal(false);
    setNotice("Lead added to your demo workspace.");
    window.setTimeout(() => setNotice(""), 3500);
  }

  return (
    <main className="app-shell">
      <aside className={`sidebar ${mobileNav ? "sidebar-open" : ""}`}>
        <div className="brand"><div className="brand-mark"><Activity size={19} /></div><span>nexus</span><span className="brand-tag">BETA</span></div>
        <div className="workspace-switch"><div className="workspace-avatar">N</div><div><strong>Nexus Studio</strong><small>Free workspace</small></div><ChevronDown size={15} /></div>
        <div className="nav-label">WORKSPACE</div>
        <nav className="main-nav">
          {[["Overview", LayoutDashboard], ["Leads", Users], ["Pipeline", TrendingUp], ["Customers", BriefcaseBusiness], ["Analytics", Target]].map(([label, Icon]) => {
            const ItemIcon = Icon as typeof LayoutDashboard;
            return <button key={label as string} className={activeNav === label ? "nav-item active" : "nav-item"} onClick={() => { setActiveNav(label as string); setMobileNav(false); }}><ItemIcon size={18} /><span>{label as string}</span>{label === "Leads" && <em>{leads.length}</em>}</button>;
          })}
        </nav>
        <div className="nav-label team-label">MANAGE</div>
        <nav className="main-nav">
          <button className="nav-item" onClick={() => setNotice("Team management is on the roadmap.")}><Users size={18} /><span>Team members</span></button>
          <button className="nav-item" onClick={() => setNotice("Workspace settings are on the roadmap.")}><Settings2 size={18} /><span>Settings</span></button>
        </nav>
        <div className="sidebar-bottom"><div className="upgrade-card"><div className="upgrade-icon"><Sparkles size={16} /></div><strong>Make better decisions</strong><p>Unlock deeper insights as your team grows.</p><button onClick={() => setNotice("You're viewing the product demo.")}>Explore plans <ArrowUpRight size={14} /></button></div><div className="profile-row"><div className="profile-avatar">R</div><div><strong>Reza Iswandi</strong><small>Workspace owner</small></div><MoreHorizontal size={18} /></div></div>
      </aside>

      {mobileNav && <button className="mobile-scrim" aria-label="Close navigation" onClick={() => setMobileNav(false)} />}
      <section className="main-panel">
        <header className="topbar"><div className="topbar-left"><button className="icon-button mobile-menu" onClick={() => setMobileNav(!mobileNav)} aria-label="Toggle navigation"><Menu size={19} /></button><span className="breadcrumb">Workspace</span><span className="crumb-slash">/</span><strong>{activeNav}</strong></div><div className="topbar-actions"><div className="search-box"><Search size={16} /><input aria-label="Search leads" placeholder="Search anything..." value={query} onChange={(e) => setQuery(e.target.value)} /><kbd>⌘ K</kbd></div><button className="icon-button" aria-label="Help" onClick={() => setNotice("Help center is coming soon.")}><CircleHelp size={18} /></button><button className="icon-button notification" aria-label="Notifications" onClick={() => setNotice("You're all caught up.")}><Bell size={18} /><i /></button><div className="top-avatar">R</div></div></header>

        <div className="content-wrap">
          <div className="welcome-row"><div><div className="eyebrow"><span className="live-dot" /> YOUR BUSINESS AT A GLANCE</div><h1>{activeNav === "Overview" ? "Good morning, Reza" : activeNav}</h1><p>Here’s what’s happening with your sales today.</p></div><div className="date-pill"><CalendarDays size={16} /> Dec 22, 2026 <ChevronDown size={14} /></div></div>
          <div className="toolbar"><div className="period-tabs"><button className="selected">7 days</button><button onClick={() => setNotice("30-day reporting will be available with analytics.")}>30 days</button><button onClick={() => setNotice("Custom date range is coming soon.")}>Custom</button></div><div className="toolbar-actions"><button className="secondary-button" onClick={() => setNotice("Your demo report is ready to export once data is connected.")}><Download size={15} /> Export</button><button className="primary-button" onClick={() => setShowModal(true)}><Plus size={16} /> Add lead</button></div></div>

          <section className="metrics-grid">
            <article className="metric-card"><div className="metric-top"><span>Total revenue</span><span className="metric-icon purple"><TrendingUp size={17} /></span></div><div className="metric-value">$48,290</div><div className="metric-foot"><span className="trend positive"><ArrowUpRight size={14} /> 12.8%</span><span>vs. last period</span></div><div className="sparkline purple-line"><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /></div></article>
            <article className="metric-card"><div className="metric-top"><span>Active deals</span><span className="metric-icon blue"><BriefcaseBusiness size={17} /></span></div><div className="metric-value">24</div><div className="metric-foot"><span className="trend positive"><ArrowUpRight size={14} /> 8.2%</span><span>vs. last period</span></div><div className="sparkline blue-line"><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /></div></article>
            <article className="metric-card"><div className="metric-top"><span>New leads</span><span className="metric-icon orange"><Users size={17} /></span></div><div className="metric-value">{leads.length + 18}</div><div className="metric-foot"><span className="trend positive"><ArrowUpRight size={14} /> 18.4%</span><span>vs. last period</span></div><div className="sparkline orange-line"><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /></div></article>
            <article className="metric-card"><div className="metric-top"><span>Conversion rate</span><span className="metric-icon green"><Target size={17} /></span></div><div className="metric-value">24.8%</div><div className="metric-foot"><span className="trend negative"><ArrowDownRight size={14} /> 2.1%</span><span>vs. last period</span></div><div className="sparkline green-line"><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /><span /></div></article>
          </section>

          <section className="dashboard-grid"><article className="panel revenue-panel"><div className="panel-heading"><div><h2>Revenue overview</h2><p>Track your revenue performance over time.</p></div><button className="select-button" onClick={() => setNotice("Showing the last 7 days.")}>Weekly <ChevronDown size={14} /></button></div><div className="revenue-summary"><strong>$48,290.00</strong><span className="trend positive"><ArrowUpRight size={14} /> 12.8%</span><small>Compared to $42,840 last period</small></div><div className="chart-wrap"><div className="chart-y"><span>$15k</span><span>$10k</span><span>$5k</span><span>$0</span></div><div className="chart-area"><div className="chart-gridlines"><i /><i /><i /><i /></div><svg viewBox="0 0 620 190" preserveAspectRatio="none" role="img" aria-label="Revenue trend chart"><defs><linearGradient id="fill" x1="0" x2="0" y1="0" y2="1"><stop offset="0%" stopColor="#7667e8" stopOpacity=".22" /><stop offset="100%" stopColor="#7667e8" stopOpacity="0" /></linearGradient></defs><path d="M0 150 C35 140 45 115 85 125 S135 140 170 102 S225 120 255 92 S300 105 340 75 S390 94 425 62 S480 82 510 48 S565 65 620 20 L620 190 L0 190Z" fill="url(#fill)" /><path d="M0 150 C35 140 45 115 85 125 S135 140 170 102 S225 120 255 92 S300 105 340 75 S390 94 425 62 S480 82 510 48 S565 65 620 20" fill="none" stroke="#7968e9" strokeWidth="3" vectorEffect="non-scaling-stroke" strokeLinecap="round" /></svg><div className="chart-x"><span>Mon</span><span>Tue</span><span>Wed</span><span>Thu</span><span>Fri</span><span>Sat</span><span>Sun</span></div></div></div></article>
            <article className="panel pipeline-panel"><div className="panel-heading"><div><h2>Deals by stage</h2><p>Current pipeline distribution.</p></div><button className="more-button" aria-label="More pipeline options" onClick={() => setNotice("Pipeline report options are coming soon.")}><MoreHorizontal size={19} /></button></div><div className="pipeline-total"><strong>$126,400</strong><span>total pipeline value</span></div><div className="pipeline-bar"><i /><i /><i /><i /><i /></div><div className="stage-list">{[["Negotiation","$42,800","34%","stage-purple"],["Proposal","$31,600","25%","stage-blue"],["Qualified","$27,000","21%","stage-green"],["New","$25,000","20%","stage-orange"]].map(([name,value,percent,cls]) => <div className="stage-row" key={name}><span className={`stage-dot ${cls}`} /> <span>{name}</span><strong>{value}</strong><small>{percent}</small></div>)}</div></article></section>

          <section className="panel leads-panel"><div className="panel-heading leads-heading"><div><h2>Recent leads</h2><p>Keep track of your newest opportunities.</p></div><button className="text-button" onClick={() => setActiveNav("Leads")}>View all leads <ArrowUpRight size={14} /></button></div><div className="table-toolbar"><div className="table-search"><Search size={15} /><input placeholder="Search leads..." value={query} onChange={(e) => setQuery(e.target.value)} /></div><label className="filter-select"><Filter size={14} /><select value={stageFilter} onChange={(e) => setStageFilter(e.target.value)}><option>All stages</option>{stages.map((stage) => <option key={stage}>{stage}</option>)}</select></label></div><div className="table-scroll"><table><thead><tr><th>LEAD</th><th>COMPANY</th><th>VALUE</th><th>STAGE</th><th>OWNER</th><th /></tr></thead><tbody>{filtered.map((lead) => <tr key={lead.id}><td><div className="lead-person"><span className={`lead-avatar ${lead.color}`}>{lead.initials}</span><span><strong>{lead.name}</strong><small>{lead.email}</small></span></div></td><td>{lead.company}</td><td className="value-cell">{money(lead.value)}</td><td><span className={`status status-${lead.stage.toLowerCase()}`}>{lead.stage}</span></td><td><span className="owner-avatar">{lead.owner}</span></td><td><button className="more-button" aria-label={`More options for ${lead.name}`} onClick={() => setNotice(`Lead: ${lead.name} · ${lead.company}`)}><MoreHorizontal size={18} /></button></td></tr>)}</tbody></table>{filtered.length === 0 && <div className="empty-state">No leads match your search.</div>}</div><div className="table-footer"><span>Showing <strong>{filtered.length}</strong> of <strong>{leads.length}</strong> demo leads</span><span className="demo-note"><Zap size={13} /> Demo data</span></div></section>
          <footer className="page-footer"><span>© 2026 Nexus Intelligence</span><span><span className="footer-dot" /> All systems operational</span></footer>
        </div>
      </section>

      {showModal && <div className="modal-backdrop" onMouseDown={(e) => { if (e.target === e.currentTarget) setShowModal(false); }}><section className="modal"><div className="modal-head"><div><span className="modal-kicker">NEW OPPORTUNITY</span><h2>Add a lead</h2><p>Create a lead in your demo workspace.</p></div><button className="icon-button" onClick={() => setShowModal(false)} aria-label="Close"><X size={18} /></button></div><form onSubmit={addLead}><label>Contact name<input required value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} placeholder="e.g. Alex Morgan" /></label><label>Company<input required value={form.company} onChange={(e) => setForm({ ...form, company: e.target.value })} placeholder="Company name" /></label><label>Email address<input type="email" value={form.email} onChange={(e) => setForm({ ...form, email: e.target.value })} placeholder="alex@company.com" /></label><label>Estimated deal value<input type="number" min="0" value={form.value} onChange={(e) => setForm({ ...form, value: e.target.value })} placeholder="5000" /></label><div className="modal-actions"><button type="button" className="secondary-button" onClick={() => setShowModal(false)}>Cancel</button><button type="submit" className="primary-button"><Plus size={15} /> Create lead</button></div></form></section></div>}
      {notice && <div className="toast"><span>{notice}</span><button onClick={() => setNotice("")} aria-label="Dismiss"><X size={15} /></button></div>}
    </main>
  );
}