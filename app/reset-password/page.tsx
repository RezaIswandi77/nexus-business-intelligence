"use client";

import { useEffect, useMemo, useState, type FormEvent } from "react";
import { Activity, CheckCircle2, XCircle } from "lucide-react";
import { createClient } from "@/lib/supabase/client";

export default function ResetPasswordPage() {
  const supabase = useMemo(() => createClient(), []);
  const [checking, setChecking] = useState(true);
  const [sessionReady, setSessionReady] = useState(false);
  const [password, setPassword] = useState("");
  const [confirmation, setConfirmation] = useState("");
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState("");
  const [success, setSuccess] = useState(false);

  useEffect(() => {
    let active = true;
    supabase.auth.getUser().then(({ data, error: authError }) => {
      if (!active) return;
      setSessionReady(Boolean(data.user) && !authError);
      if (!data.user || authError) setError("This password reset link is invalid or has expired. Request a new one from the sign-in page.");
      setChecking(false);
    }).catch(() => {
      if (!active) return;
      setError("This password reset link is invalid or has expired. Request a new one from the sign-in page.");
      setChecking(false);
    });
    return () => { active = false; };
  }, [supabase]);

  async function updatePassword(event: FormEvent) {
    event.preventDefault();
    if (password.length < 8) {
      setError("Use at least 8 characters for your new password.");
      return;
    }
    if (password !== confirmation) {
      setError("The passwords do not match.");
      return;
    }

    setLoading(true);
    setError("");
    try {
      const { error: updateError } = await supabase.auth.updateUser({ password });
      if (updateError) throw updateError;
      setSuccess(true);
    } catch (updateError) {
      setError(updateError instanceof Error ? updateError.message : "Unable to update your password. Please try again.");
    } finally {
      setLoading(false);
    }
  }

  return (
    <main className="auth-screen">
      <section className="auth-card">
        <div className="brand"><div className="brand-mark"><Activity size={19}/></div><span>nexus</span><span className="brand-tag">ACCOUNT SECURITY</span></div>
        {checking ? (
          <><h1>Checking reset link</h1><p>Please wait while we verify your session.</p></>
        ) : success ? (
          <><div style={{ color: "#159b72", marginBottom: 12 }}><CheckCircle2 size={28}/></div><h1>Password updated</h1><p>Your password has been changed. You can continue to your workspace.</p><button className="primary-button auth-submit" onClick={() => window.location.assign("/")}>Continue to Nexus</button></>
        ) : !sessionReady ? (
          <><div style={{ color: "#d45f4d", marginBottom: 12 }}><XCircle size={28}/></div><h1>Reset link expired</h1><p>{error}</p><button className="primary-button auth-submit" onClick={() => window.location.assign("/")}>Back to sign in</button></>
        ) : (
          <><div className="eyebrow"><span className="live-dot"/> SECURE ACCOUNT RECOVERY</div><h1>Choose a new password</h1><p>Use a strong password you do not use on other sites.</p>
            <form className="auth-form" onSubmit={updatePassword}>
              <label>New password<input required minLength={8} type="password" autoComplete="new-password" value={password} onChange={e=>setPassword(e.target.value)} placeholder="At least 8 characters"/></label>
              <label>Confirm password<input required minLength={8} type="password" autoComplete="new-password" value={confirmation} onChange={e=>setConfirmation(e.target.value)} placeholder="Enter it again"/></label>
              <button className="primary-button auth-submit" disabled={loading}>{loading ? "Updating…" : "Update password"}</button>
            </form>
            {error && <p role="alert" style={{ color: "#c44", fontSize: 12 }}>{error}</p>}
          </>
        )}
      </section>
    </main>
  );
}
