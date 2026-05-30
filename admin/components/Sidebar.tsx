"use client";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useState } from "react";
import { clearToken } from "@/lib/api";
import {
  LayoutDashboard, Upload, HelpCircle, ClipboardList,
  GraduationCap, LogOut, BookOpen, ShieldCheck,
} from "lucide-react";

const nav = [
  { href: "/dashboard",           label: "Dashboard",       icon: LayoutDashboard },
  { href: "/dashboard/upload",    label: "Bulk PDF Upload", icon: Upload },
  { href: "/dashboard/questions", label: "MCQ Questions",   icon: HelpCircle },
  { href: "/dashboard/exams",     label: "Exams",           icon: ClipboardList },
  { href: "/dashboard/students",  label: "Students",        icon: GraduationCap },
];

const PHASES = [
  { label: "Signing out…",        pct: 30 },
  { label: "Clearing session…",   pct: 65 },
  { label: "Redirecting…",        pct: 100 },
];

export default function Sidebar() {
  const path   = usePathname();
  const router = useRouter();
  const [loggingOut, setLoggingOut] = useState(false);
  const [phase,      setPhase]      = useState(0);

  async function logout() {
    setLoggingOut(true);
    setPhase(0);

    await delay(900);
    setPhase(1);
    clearToken();

    await delay(900);
    setPhase(2);

    await delay(700);
    router.push("/");
  }

  const currentPhase = PHASES[phase];

  return (
    <>
      {/* ── Full-screen logout overlay ── */}
      {loggingOut && (
        <div
          className="fixed inset-0 flex flex-col items-center justify-center z-50"
          style={{
            background: "linear-gradient(135deg, #0d1b2e 0%, #1a2a45 60%, #0f1f35 100%)",
            animation: "fadeIn 0.25s ease-out",
          }}
        >
          {/* Icon */}
          <div
            className="w-20 h-20 rounded-3xl flex items-center justify-center mb-8"
            style={{
              background: "linear-gradient(135deg, #4f46e5, #7c3aed)",
              boxShadow: "0 0 40px rgba(99,102,241,0.4)",
              animation: "scaleIn 0.3s ease-out",
            }}
          >
            {phase < 2
              ? <LogOut size={34} className="text-white" />
              : <ShieldCheck size={34} className="text-white" />}
          </div>

          {/* Status text */}
          <p
            className="text-lg font-semibold mb-2 tracking-wide"
            style={{ color: "#e2e8f0", animation: "slideUp 0.3s ease-out" }}
          >
            {currentPhase.label}
          </p>
          <p className="text-sm mb-10" style={{ color: "#475569" }}>
            Study App Admin Panel
          </p>

          {/* Progress bar */}
          <div
            className="w-64 h-1 rounded-full overflow-hidden"
            style={{ background: "rgba(255,255,255,0.07)" }}
          >
            <div
              className="h-full rounded-full"
              style={{
                width: `${currentPhase.pct}%`,
                background: "linear-gradient(90deg, #4f46e5, #7c3aed, #818cf8)",
                transition: "width 0.7s cubic-bezier(0.4,0,0.2,1)",
                boxShadow: "0 0 10px rgba(99,102,241,0.6)",
              }}
            />
          </div>

          {/* Pulsing dots */}
          <div className="flex gap-2 mt-8">
            {[0, 1, 2].map((i) => (
              <div
                key={i}
                className="w-2 h-2 rounded-full"
                style={{
                  background: i <= phase ? "#6366f1" : "rgba(255,255,255,0.1)",
                  boxShadow: i <= phase ? "0 0 6px rgba(99,102,241,0.8)" : "none",
                  transition: "all 0.4s ease",
                  transform: i === phase ? "scale(1.4)" : "scale(1)",
                }}
              />
            ))}
          </div>
        </div>
      )}

      {/* Keyframes */}
      <style>{`
        @keyframes fadeIn   { from { opacity: 0 }            to { opacity: 1 } }
        @keyframes scaleIn  { from { transform: scale(0.7) } to { transform: scale(1) } }
        @keyframes slideUp  { from { opacity: 0; transform: translateY(10px) } to { opacity: 1; transform: translateY(0) } }
      `}</style>

      {/* ── Sidebar ── */}
      <aside className="w-64 h-full bg-slate-900 flex flex-col">
        {/* Logo */}
        <div className="p-6 border-b border-slate-800">
          <div className="flex items-center gap-3">
            <div className="w-9 h-9 rounded-xl bg-indigo-600 flex items-center justify-center"
              style={{ boxShadow: "0 0 12px rgba(99,102,241,0.4)" }}>
              <BookOpen size={18} className="text-white" />
            </div>
            <div>
              <p className="text-white font-bold text-sm leading-tight">Study App</p>
              <p className="text-slate-500 text-xs">Admin Panel</p>
            </div>
          </div>
        </div>

        {/* Nav */}
        <nav className="flex-1 p-4 space-y-1">
          {nav.map(({ href, label, icon: Icon }) => {
            const active = path === href;
            return (
              <Link
                key={href}
                href={href}
                className={`flex items-center gap-3 px-4 py-2.5 rounded-xl text-sm font-medium transition-all ${
                  active
                    ? "bg-indigo-600 text-white shadow-lg shadow-indigo-900/40"
                    : "text-slate-400 hover:text-white hover:bg-slate-800"
                }`}
              >
                <Icon size={17} />
                {label}
              </Link>
            );
          })}
        </nav>

        {/* Sign out */}
        <div className="p-4 border-t border-slate-800">
          <button
            onClick={logout}
            disabled={loggingOut}
            className="w-full flex items-center gap-3 px-4 py-2.5 rounded-xl text-sm font-medium transition-all group disabled:opacity-40"
            style={{ color: "#ef4444" }}
            onMouseEnter={(e) => (e.currentTarget.style.background = "rgba(239,68,68,0.08)")}
            onMouseLeave={(e) => (e.currentTarget.style.background = "transparent")}
          >
            <LogOut size={17} className="group-hover:-translate-x-0.5 transition-transform" />
            Sign out
          </button>
        </div>
      </aside>
    </>
  );
}

function delay(ms: number) {
  return new Promise((r) => setTimeout(r, ms));
}
