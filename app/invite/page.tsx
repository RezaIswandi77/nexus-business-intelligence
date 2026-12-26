"use client";

import { useEffect, useMemo, useState } from "react";
import { useRouter, useSearchParams } from "next/navigation";
import { CheckCircle2, LoaderCircle, XCircle } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

type Status = "loading" | "success" | "error";

export default function AcceptInvitationPage() {
  const supabase = useMemo(() => createClient(), []);
  const router = useRouter();
  const searchParams = useSearchParams();
  const invitationId = searchParams.get("invitation");
  const [status, setStatus] = useState<Status>("loading");
  const [message, setMessage] = useState("Checking your invitation…");

  useEffect(() => {
    let active = true;

    async function acceptInvitation() {
      if (!invitationId) {
        setStatus("error");
        setMessage("The invitation link is incomplete.");
        return;
      }

      const { data: { user }, error: userError } = await supabase.auth.getUser();
      if (userError || !user) {
        setStatus("error");
        setMessage("You need to sign in with the invited email address before accepting this invitation.");
        return;
      }

      const { error } = await supabase.rpc("accept_workspace_invitation", {
        p_invitation_id: invitationId,
      });
      if (!active) return;

      if (error) {
        setStatus("error");
        setMessage(error.message);
        return;
      }

      setStatus("success");
      setMessage("Your workspace access is ready. You can continue to Nexus.");
    }

    void acceptInvitation();
    return () => { active = false; };
  }, [invitationId, supabase]);

  return (
    <main style={{ minHeight: "100vh", display: "grid", placeItems: "center", padding: 24, background: "#fafafd" }}>
      <section style={{ width: "min(440px, 100%)", background: "#fff", border: "1px solid #ececf1", borderRadius: 16, padding: 32, textAlign: "center" }}>
        <div style={{ width: 44, height: 44, borderRadius: 12, margin: "0 auto 18px", display: "grid", placeItems: "center", background: status === "success" ? "#e8f8f1" : status === "error" ? "#fff0ed" : "#f0edff", color: status === "success" ? "#159b72" : status === "error" ? "#d45f4d" : "#7968e9" }}>
          {status === "loading" ? <LoaderCircle size={22} className="animate-spin" /> : status === "success" ? <CheckCircle2 size={22} /> : <XCircle size={22} />}
        </div>
        <p style={{ margin: "0 0 8px", color: "#7968e9", fontSize: 10, fontWeight: 700, letterSpacing: 1 }}>NEXUS WORKSPACE INVITATION</p>
        <h1 style={{ margin: "0 0 10px", fontSize: 23, color: "#20212b" }}>{status === "success" ? "Invitation accepted" : status === "error" ? "Could not accept invitation" : "Accepting invitation"}</h1>
        <p style={{ margin: "0 0 22px", color: "#858694", fontSize: 13, lineHeight: 1.6 }}>{message}</p>
        {status === "success" ? (
          <button onClick={() => router.replace("/")} style={{ border: 0, borderRadius: 8, padding: "11px 18px", background: "#7464df", color: "#fff", fontWeight: 600 }}>Continue to Nexus</button>
        ) : status === "error" ? (
          <button onClick={() => router.replace("/")} style={{ border: "1px solid #ececf1", borderRadius: 8, padding: "11px 18px", background: "#fff", color: "#555", fontWeight: 600 }}>Back to sign in</button>
        ) : null}
      </section>
    </main>
  );
}
