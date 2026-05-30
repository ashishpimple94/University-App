"use client";
import { useEffect, useState } from "react";
import { api } from "@/lib/api";
import Link from "next/link";
import {
  GraduationCap, FileText, HelpCircle, ClipboardList,
  CheckSquare, Upload, Table2, Timer, Users, TrendingUp,
  AlertTriangle,
} from "lucide-react";

interface Stats {
  students: number;
  documents: number;
  questions: number;
  exams: number;
  submittedAttempts: number;
}

export default function DashboardPage() {
  const [stats, setStats] = useState<Stats | null>(null);
  const [error, setError] = useState("");

  useEffect(() => {
    api.get("/admin/stats/overview")
      .then((d) => setStats(d))
      .catch((e) => setError(e.message));
  }, []);

  const cards = stats ? [
    { label: "Students",    value: stats.students,         icon: GraduationCap, color: "bg-blue-50 text-blue-600 border-blue-100",   link: "/dashboard/students" },
    { label: "Documents",   value: stats.documents,        icon: FileText,       color: "bg-emerald-50 text-emerald-600 border-emerald-100", link: "/dashboard/upload" },
    { label: "Questions",   value: stats.questions,        icon: HelpCircle,     color: "bg-violet-50 text-violet-600 border-violet-100",   link: "/dashboard/questions" },
    { label: "Exams",       value: stats.exams,            icon: ClipboardList,  color: "bg-orange-50 text-orange-600 border-orange-100",   link: "/dashboard/exams" },
    { label: "Submissions", value: stats.submittedAttempts,icon: CheckSquare,    color: "bg-teal-50 text-teal-600 border-teal-100",        link: "/dashboard/students" },
  ] : [];

  const quickActions = [
    { href: "/dashboard/upload",    label: "Bulk Upload PDFs", desc: "Upload multiple PDFs at once",      icon: Upload },
    { href: "/dashboard/questions", label: "Import MCQ CSV",   desc: "Paste or upload CSV of questions",  icon: Table2 },
    { href: "/dashboard/exams",     label: "Create Exam",      desc: "Set timer, pick questions, publish",icon: Timer },
    { href: "/dashboard/students",  label: "View Students",    desc: "See all registered students",       icon: Users },
  ];

  return (
    <div>
      <div className="flex items-center gap-3 mb-1">
        <TrendingUp size={22} className="text-indigo-500" />
        <h1 className="text-2xl font-bold text-slate-800">Dashboard</h1>
      </div>
      <p className="text-slate-500 text-sm mb-8 ml-9">Overview of your Study App content</p>

      {error && (
        <div className="flex items-center gap-3 bg-red-50 border border-red-200 text-red-700 rounded-xl px-4 py-3 text-sm mb-6">
          <AlertTriangle size={16} className="shrink-0" />
          {error} — make sure the backend is running on port 3001
        </div>
      )}

      {/* Stats */}
      <div className="grid grid-cols-2 lg:grid-cols-5 gap-4 mb-10">
        {stats
          ? cards.map(({ label, value, icon: Icon, color, link }) => (
              <Link
                key={label}
                href={link}
                className={`rounded-2xl p-5 border ${color} hover:scale-105 transition-transform cursor-pointer`}
              >
                <Icon size={24} className="mb-3 opacity-70" />
                <div className="text-3xl font-bold">{value}</div>
                <div className="text-sm font-medium mt-1 opacity-70">{label}</div>
              </Link>
            ))
          : Array.from({ length: 5 }).map((_, i) => (
              <div key={i} className="rounded-2xl p-5 bg-slate-100 animate-pulse h-28" />
            ))}
      </div>

      {/* Quick Actions */}
      <h2 className="text-lg font-semibold text-slate-700 mb-4">Quick Actions</h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {quickActions.map(({ href, label, desc, icon: Icon }) => (
          <Link
            key={href}
            href={href}
            className="bg-white rounded-2xl border border-slate-100 shadow-sm hover:shadow-md hover:border-indigo-100 p-5 transition group"
          >
            <div className="w-10 h-10 rounded-xl bg-indigo-50 flex items-center justify-center mb-4 group-hover:bg-indigo-100 transition">
              <Icon size={20} className="text-indigo-600" />
            </div>
            <div className="font-semibold text-slate-800 group-hover:text-indigo-600 transition text-sm">{label}</div>
            <div className="text-xs text-slate-400 mt-1">{desc}</div>
          </Link>
        ))}
      </div>
    </div>
  );
}
