"use client";
import { useEffect, useState } from "react";
import { api } from "@/lib/api";
import { GraduationCap, Search, AlertCircle, ClipboardCheck, Calendar } from "lucide-react";

interface Student {
  id: string; identifier: string; name: string;
  city: string; college_name: string; batch: string;
  created_at: string; attempts: number;
}

export default function StudentsPage() {
  const [students, setStudents] = useState<Student[]>([]);
  const [error,    setError]    = useState("");
  const [search,   setSearch]   = useState("");

  useEffect(() => {
    api.get("/admin/stats/students")
      .then((d) => setStudents(d.students ?? []))
      .catch((e: unknown) => setError(e instanceof Error ? e.message : "Failed"));
  }, []);

  const filtered = students.filter((s) => {
    const q = search.toLowerCase();
    return (
      s.identifier?.toLowerCase().includes(q) ||
      s.name?.toLowerCase().includes(q) ||
      s.city?.toLowerCase().includes(q) ||
      s.college_name?.toLowerCase().includes(q)
    );
  });

  return (
    <div>
      <div className="flex items-center gap-3 mb-1">
        <GraduationCap size={22} className="text-indigo-500" />
        <h1 className="text-2xl font-bold text-slate-800">Students</h1>
      </div>
      <p className="text-slate-500 text-sm mb-6 ml-9">All registered students and their exam attempt counts.</p>

      {/* Search */}
      <div className="relative max-w-md mb-6">
        <Search size={15} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
        <input type="text" value={search} onChange={(e) => setSearch(e.target.value)}
          placeholder="Search by name, email, city, college…"
          className="w-full pl-10 pr-4 py-2.5 border border-slate-200 rounded-xl text-sm focus:outline-none focus:ring-2 focus:ring-indigo-500" />
      </div>

      {error && (
        <div className="flex items-center gap-2 bg-red-50 border border-red-200 text-red-600 rounded-xl px-4 py-3 text-sm mb-6">
          <AlertCircle size={15} className="shrink-0" /> {error}
        </div>
      )}

      <div className="bg-white rounded-2xl border border-slate-100 shadow-sm overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full text-sm">
            <thead>
              <tr className="bg-slate-50 border-b border-slate-100 text-left">
                {["Identifier", "Name", "City", "College", "Batch", "Attempts", "Joined"].map((h, i) => (
                  <th key={h} className={`px-5 py-3 font-medium text-slate-500 text-xs uppercase tracking-wide ${i >= 5 ? "text-right" : ""}`}>{h}</th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-50">
              {filtered.length === 0 ? (
                <tr>
                  <td colSpan={7} className="px-6 py-14 text-center">
                    <GraduationCap size={36} className="mx-auto mb-3 text-slate-200" />
                    <p className="text-slate-400 text-sm">
                      {students.length === 0 ? "No students registered yet." : "No results for your search."}
                    </p>
                  </td>
                </tr>
              ) : filtered.map((s) => (
                <tr key={s.id} className="hover:bg-slate-50 transition">
                  <td className="px-5 py-3 font-mono text-xs text-slate-500 max-w-[140px] truncate">{s.identifier}</td>
                  <td className="px-5 py-3 font-medium text-slate-800">
                    {s.name || <span className="text-slate-300 font-normal">—</span>}
                  </td>
                  <td className="px-5 py-3 text-slate-500">{s.city || <span className="text-slate-300">—</span>}</td>
                  <td className="px-5 py-3 text-slate-500 max-w-[160px] truncate">{s.college_name || <span className="text-slate-300">—</span>}</td>
                  <td className="px-5 py-3 text-slate-500">{s.batch || <span className="text-slate-300">—</span>}</td>
                  <td className="px-5 py-3 text-right">
                    <span className={`inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full text-xs font-semibold ${
                      s.attempts > 0 ? "bg-indigo-50 text-indigo-600" : "bg-slate-100 text-slate-400"
                    }`}>
                      <ClipboardCheck size={10} /> {s.attempts}
                    </span>
                  </td>
                  <td className="px-5 py-3 text-right">
                    <span className="inline-flex items-center gap-1 text-xs text-slate-400">
                      <Calendar size={10} />
                      {s.created_at ? new Date(s.created_at).toLocaleDateString() : "—"}
                    </span>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        {filtered.length > 0 && (
          <div className="px-5 py-3 border-t border-slate-50 text-xs text-slate-400 flex items-center justify-between">
            <span>Showing {filtered.length} of {students.length} students</span>
            {search && (
              <button onClick={() => setSearch("")} className="text-indigo-500 hover:underline">Clear filter</button>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
