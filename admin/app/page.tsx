"use client";
import { useState } from "react";
import { useRouter } from "next/navigation";
import { api, saveToken } from "@/lib/api";
import { Lock, Globe, Eye, EyeOff, BookOpen } from "lucide-react";

export default function LoginPage() {
  const router   = useRouter();
  const [email,    setEmail]    = useState("");
  const [password, setPassword] = useState("");
  const [remember, setRemember] = useState(false);
  const [showPass, setShowPass] = useState(false);
  const [step,     setStep]     = useState<"email" | "password">("email");
  const [error,    setError]    = useState("");
  const [loading,  setLoading]  = useState(false);

  function handleNext(e: React.FormEvent) {
    e.preventDefault();
    if (step === "email") {
      if (!email.trim()) { setError("User ID is required"); return; }
      setError("");
      setStep("password");
      return;
    }
    handleLogin();
  }

  async function handleLogin() {
    setLoading(true);
    setError("");
    try {
      const data = await api.post("/auth/admin/login", { email, password });
      saveToken(data.token);
      // Minimum 2.5 s spinner so user sees the animation clearly
      await new Promise((r) => setTimeout(r, 2500));
      router.push("/dashboard");
    } catch (err: unknown) {
      // Keep spinner visible for 1 s even on error — feel polished
      await new Promise((r) => setTimeout(r, 1000));
      setLoading(false);
      setError(err instanceof Error ? err.message : "Invalid credentials");
    }
  }

  const inputBase: React.CSSProperties = {
    background: "rgba(255,255,255,0.05)",
    border: "1.5px solid rgba(99,102,241,0.5)",
    color: "#fff",
    outline: "none",
  };

  function onFocusStyle(e: React.FocusEvent<HTMLInputElement>) {
    e.target.style.border = "1.5px solid #6366f1";
    e.target.style.boxShadow = "0 0 0 3px rgba(99,102,241,0.2)";
  }
  function onBlurStyle(e: React.FocusEvent<HTMLInputElement>) {
    e.target.style.border = "1.5px solid rgba(99,102,241,0.4)";
    e.target.style.boxShadow = "none";
  }

  return (
    <div
      className="min-h-screen flex flex-col"
      style={{ background: "linear-gradient(135deg, #0d1b2e 0%, #1a2a45 50%, #0f1f35 100%)" }}
    >
      {/* Top bar */}
      <div className="flex items-center justify-between px-8 py-5">
        <div className="flex items-center gap-2" style={{ color: "#4a5568" }}>
          <Lock size={13} />
          <span className="text-xs">Secure connection</span>
        </div>
        <button className="flex items-center gap-2 text-sm border px-4 py-1.5 rounded-full transition"
          style={{ color: "#94a3b8", borderColor: "rgba(255,255,255,0.12)" }}>
          <Globe size={13} />
          Languages
          <span className="text-xs opacity-60">▾</span>
        </button>
      </div>

      {/* Center card */}
      <div className="flex-1 flex items-center justify-center px-4 pb-16">
        <div
          className="w-full max-w-md rounded-2xl p-10 shadow-2xl relative overflow-hidden"
          style={{ background: "rgba(15,25,45,0.95)", border: "1px solid rgba(255,255,255,0.07)" }}
        >
          {/* Logo */}
          <div className="flex flex-col items-center mb-9">
            <div className="w-16 h-16 rounded-2xl flex items-center justify-center mb-4"
              style={{ background: "linear-gradient(135deg, #4f46e5, #7c3aed)" }}>
              <BookOpen size={30} className="text-white" />
            </div>
            <h1 className="text-white text-xl font-bold text-center">
              Welcome to Study App Admin
            </h1>
          </div>

          <form onSubmit={handleNext} className="space-y-5">

            {/* User ID */}
            <div>
              <label className="block text-sm font-medium mb-2" style={{ color: "#a0aec0" }}>
                User ID
              </label>
              <input
                type="email"
                value={email}
                onChange={(e) => { setEmail(e.target.value); setError(""); }}
                autoFocus
                disabled={step === "password" || loading}
                className="w-full px-4 py-3 rounded-lg text-sm transition disabled:opacity-50"
                style={{ ...inputBase }}
                onFocus={onFocusStyle}
                onBlur={onBlurStyle}
              />
            </div>

            {/* Password */}
            {step === "password" && (
              <div>
                <label className="block text-sm font-medium mb-2" style={{ color: "#a0aec0" }}>
                  Password
                </label>
                <div className="relative">
                  <input
                    type={showPass ? "text" : "password"}
                    value={password}
                    onChange={(e) => { setPassword(e.target.value); setError(""); }}
                    autoFocus
                    disabled={loading}
                    className="w-full pl-4 pr-11 py-3 rounded-lg text-sm transition disabled:opacity-50"
                    style={{ ...inputBase }}
                    onFocus={onFocusStyle}
                    onBlur={onBlurStyle}
                  />
                  <button
                    type="button"
                    onClick={() => setShowPass((p) => !p)}
                    className="absolute right-3 top-1/2 -translate-y-1/2 transition"
                    style={{ color: "#64748b" }}
                  >
                    {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                  </button>
                </div>
              </div>
            )}

            {/* Remember user ID */}
            <div className="flex items-center gap-2.5">
              <div
                onClick={() => !loading && setRemember((r) => !r)}
                className="w-4 h-4 rounded flex items-center justify-center shrink-0 transition"
                style={{
                  border: "1.5px solid rgba(255,255,255,0.2)",
                  background: remember ? "#6366f1" : "transparent",
                  cursor: loading ? "default" : "pointer",
                }}
              >
                {remember && (
                  <svg width="10" height="8" viewBox="0 0 10 8" fill="none">
                    <path d="M1 4L3.5 6.5L9 1" stroke="white" strokeWidth="1.5"
                      strokeLinecap="round" strokeLinejoin="round"/>
                  </svg>
                )}
              </div>
              <span
                className="text-sm select-none"
                style={{ color: "#718096", cursor: loading ? "default" : "pointer" }}
                onClick={() => !loading && setRemember((r) => !r)}
              >
                Remember user ID
              </span>
            </div>

            {/* Error */}
            {error && (
              <div className="text-sm px-4 py-3 rounded-lg"
                style={{ background: "rgba(239,68,68,0.1)", border: "1px solid rgba(239,68,68,0.2)", color: "#fca5a5" }}>
                {error}
              </div>
            )}
          </form>

          {/* Bottom row */}
          <div className="flex items-center justify-end mt-8">
            {step === "password" && !loading && (
              <button
                type="button"
                onClick={() => { setStep("email"); setPassword(""); setError(""); }}
                className="text-sm mr-auto transition"
                style={{ color: "#6366f1" }}
              >
                ← Back
              </button>
            )}
            <button
              onClick={handleNext}
              disabled={loading}
              className="px-8 py-2.5 rounded-lg text-sm font-semibold transition disabled:opacity-60"
              style={{
                background: "linear-gradient(135deg, #4f46e5, #7c3aed)",
                color: "white",
                boxShadow: "0 4px 15px rgba(99,102,241,0.35)",
              }}
            >
              {step === "email" ? "Next" : "Sign in"}
            </button>
          </div>

          {/* ── ADP-style overlay spinner ── */}
          {loading && (
            <div
              className="absolute inset-0 flex flex-col items-center justify-center gap-6"
              style={{
                background: "rgba(8,15,30,0.93)",
                backdropFilter: "blur(6px)",
                zIndex: 20,
                borderRadius: "1rem",
              }}
            >
              {/* Dual-ring spinner */}
              <div className="relative w-16 h-16">
                {/* Static grey track */}
                <div className="absolute inset-0 rounded-full"
                  style={{ border: "3px solid rgba(255,255,255,0.08)" }} />
                {/* Fast outer arc */}
                <div className="absolute inset-0 rounded-full"
                  style={{
                    border: "3px solid transparent",
                    borderTopColor: "#818cf8",
                    borderRightColor: "#6366f1",
                    animation: "spin 0.9s linear infinite",
                  }} />
                {/* Slow inner ring */}
                <div className="absolute inset-2 rounded-full"
                  style={{
                    border: "2px solid transparent",
                    borderTopColor: "rgba(139,92,246,0.6)",
                    animation: "spin 1.6s linear infinite reverse",
                  }} />
                {/* Center glow dot */}
                <div className="absolute inset-0 flex items-center justify-center">
                  <div className="w-2.5 h-2.5 rounded-full"
                    style={{
                      background: "#6366f1",
                      boxShadow: "0 0 8px 3px rgba(99,102,241,0.6)",
                    }} />
                </div>
              </div>

              {/* Animated dots text */}
              <div className="flex flex-col items-center gap-1">
                <p className="text-sm font-medium tracking-widest uppercase"
                  style={{ color: "#a5b4fc", letterSpacing: "0.12em" }}>
                  Verifying
                </p>
                <div className="flex gap-1.5 mt-1">
                  {[0, 1, 2].map((i) => (
                    <div key={i} className="w-1.5 h-1.5 rounded-full"
                      style={{
                        background: "#6366f1",
                        animation: `pulse 1.2s ease-in-out ${i * 0.2}s infinite`,
                      }} />
                  ))}
                </div>
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Keyframes */}
      <style>{`
        @keyframes spin {
          to { transform: rotate(360deg); }
        }
        @keyframes pulse {
          0%, 100% { opacity: 0.2; transform: scale(0.8); }
          50%       { opacity: 1;   transform: scale(1.2); }
        }
      `}</style>

      {/* Footer */}
      <div className="text-center pb-6">
        <p className="text-xs" style={{ color: "#2d3748" }}>
          © 2024 Study App · All rights reserved
        </p>
      </div>
    </div>
  );
}
