"use client";
import { useEffect, useState } from "react";
import { api } from "@/lib/api";
import {
  ClipboardList, Timer, Loader2, CheckCircle, AlertCircle,
  Trash2, RefreshCw, Globe, EyeOff, Plus, BookOpen,
} from "lucide-react";

interface Exam {
  id: string; title: string; questionCount: number;
  durationSeconds: number; published: boolean; description: string;
}

export default function ExamsPage() {
  const [exams,         setExams]         = useState<Exam[]>([]);
  const [questionTotal, setQuestionTotal] = useState(0);
  const [error,         setError]         = useState("");
  const [creating,      setCreating]      = useState(false);
  const [createResult,  setCreateResult]  = useState("");
  const [form, setForm] = useState({
    title: "", description: "",
    questionCount: 10, durationMinutes: 15,
    shuffleQuestions: true, publish: true,
  });

  const availableCount = questionTotal;

  async function load() {
    try {
      const [ed, qd] = await Promise.all([
        api.get("/admin/exams"),
        api.get("/admin/questions?limit=1"),
      ]);
      setExams(ed.exams ?? []);
      setQuestionTotal(qd.total ?? 0);
    } catch (e: unknown) { setError(e instanceof Error ? e.message : "Failed"); }
  }

  useEffect(() => { load(); }, []);

  function set(k: string, v: unknown) {
    setForm((f) => ({ ...f, [k]: v }));
  }

  async function handleCreate(e: React.FormEvent) {
    e.preventDefault();
    if (form.questionCount > availableCount) {
      setError(`Only ${availableCount} questions available. Reduce count.`);
      return;
    }
    setCreating(true); setError(""); setCreateResult("");
    try {
      const data = await api.post("/admin/exams", {
        title: form.title,
        description: form.description,
        questionCount: form.questionCount,
        durationSeconds: form.durationMinutes * 60,
        shuffleQuestions: form.shuffleQuestions,
        publish: form.publish,
      });
      setCreateResult(`✓ Exam "${data.exam.title}" created with ${data.exam.questionCount} questions`);
      setForm((f) => ({ ...f, title: "", description: "" }));
      load();
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : "Create failed");
    } finally { setCreating(false); }
  }

  async function togglePublish(exam: Exam) {
    try {
      await api.patch(`/admin/exams/${exam.id}/publish`, { published: !exam.published });
      load();
    } catch (err: unknown) { alert(err instanceof Error ? err.message : "Failed"); }
  }

  async function handleDelete(id: string) {
    if (!confirm("Delete this exam?")) return;
    try { await api.del(`/admin/exams/${id}`); load(); }
    catch (err: unknown) { alert(err instanceof Error ? err.message : "Failed"); }
  }

  const countOk      = availableCount > 0;
  const countWarning = form.questionCount > availableCount && availableCount > 0;

  return (
    <div className="max-w-4xl mx-auto space-y-8">

      {/* Header */}
      <div>
        <div className="flex items-center gap-3 mb-1">
          <div className="w-10 h-10 rounded-2xl bg-orange-500 flex items-center justify-center shadow-lg shadow-orange-100">
            <ClipboardList size={20} className="text-white" />
          </div>
          <div>
            <h1 className="text-2xl font-bold text-slate-800">Exams</h1>
            <p className="text-slate-400 text-sm">Create timed exams — timer is enforced server-side</p>
          </div>
        </div>

        {/* Question bank pill */}
        <div className="mt-3 ml-13">
          <span className={`inline-flex items-center gap-1.5 text-xs font-semibold px-3 py-1.5 rounded-full border ${
            questionTotal > 0
              ? "bg-emerald-50 text-emerald-700 border-emerald-200"
              : "bg-red-50 text-red-500 border-red-200"
          }`}>
            <BookOpen size={11} />
            {questionTotal > 0
              ? `${questionTotal} questions in bank`
              : "No questions — add via Questions page or PDF Extract"}
          </span>
        </div>
      </div>

      {/* ── Create Form ── */}
      <div className="bg-white rounded-3xl border border-slate-100 shadow-sm overflow-hidden">
        <div className="px-8 py-5 border-b border-slate-50 bg-gradient-to-r from-slate-50 to-white">
          <div className="flex items-center gap-2.5">
            <div className="w-8 h-8 rounded-xl bg-orange-100 flex items-center justify-center">
              <Plus size={15} className="text-orange-600" />
            </div>
            <h2 className="font-bold text-slate-700">Create New Exam</h2>
          </div>
        </div>

        <form onSubmit={handleCreate} className="p-8 space-y-6">

          {/* Row 1 — Title + Description */}
          <div className="space-y-1.5">
            <label className="text-xs font-semibold text-slate-500 uppercase tracking-wide">Exam Title *</label>
            <input type="text" value={form.title} onChange={(e) => set("title", e.target.value)}
              placeholder="e.g. GK Quiz — 2024"
              className="w-full px-4 py-3 border border-slate-200 rounded-2xl text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-orange-400 focus:border-transparent transition"
              required />
          </div>

          {/* Description */}
          <div className="space-y-1.5">
            <label className="text-xs font-semibold text-slate-500 uppercase tracking-wide">
              Description <span className="font-normal text-slate-300 normal-case">— optional</span>
            </label>
            <input type="text" value={form.description} onChange={(e) => set("description", e.target.value)}
              placeholder="Shown to students before starting the exam"
              className="w-full px-4 py-3 border border-slate-200 rounded-2xl text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-orange-400 focus:border-transparent transition" />
          </div>

          {/* Row 3 — Count + Duration */}
          <div className="grid grid-cols-2 gap-5">
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-500 uppercase tracking-wide">
                Questions to include
              </label>
              <input
                type="number" min={1} max={availableCount || 999}
                value={form.questionCount}
                onChange={(e) => set("questionCount", Math.max(1, Number(e.target.value)))}
                className={`w-full px-4 py-3 border rounded-2xl text-sm focus:outline-none focus:ring-2 transition ${
                  countWarning
                    ? "border-red-300 focus:ring-red-400 bg-red-50 text-red-700"
                    : "border-slate-200 focus:ring-orange-400 text-slate-700"
                }`}
              />
              <p className={`text-xs font-medium ${
                !countOk ? "text-red-500" :
                countWarning ? "text-red-500" : "text-slate-400"
              }`}>
                {!countOk
                  ? "⚠ No questions available"
                  : countWarning
                    ? `⚠ Max available: ${availableCount} — reduce count`
                    : `✓ ${availableCount} available · randomly picked`}
              </p>
              {/* Quick-set buttons */}
              {countOk && (
                <div className="flex gap-2 flex-wrap">
                  {[5, 10, 20, availableCount].filter((n, i, a) => n <= availableCount && a.indexOf(n) === i).map((n) => (
                    <button key={n} type="button"
                      onClick={() => set("questionCount", n)}
                      className={`text-xs px-2.5 py-1 rounded-lg border transition font-semibold ${
                        form.questionCount === n
                          ? "bg-orange-500 text-white border-orange-500"
                          : "bg-slate-50 text-slate-500 border-slate-200 hover:border-orange-300 hover:text-orange-600"
                      }`}>
                      {n === availableCount ? `All (${n})` : n}
                    </button>
                  ))}
                </div>
              )}
            </div>

            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-500 uppercase tracking-wide">
                <span className="flex items-center gap-1"><Timer size={12} /> Timer (minutes)</span>
              </label>
              <input type="number" min={1} value={form.durationMinutes}
                onChange={(e) => set("durationMinutes", Number(e.target.value))}
                className="w-full px-4 py-3 border border-slate-200 rounded-2xl text-sm text-slate-700 focus:outline-none focus:ring-2 focus:ring-orange-400 transition" />
              <p className="text-xs text-slate-400">
                = {form.durationMinutes * 60}s enforced by server · ~{Math.round(form.durationMinutes * 60 / Math.max(form.questionCount, 1))}s per question
              </p>
            </div>
          </div>

          {/* Toggles */}
          <div className="flex gap-8">
            {[
              { key: "shuffleQuestions", label: "Shuffle questions" },
              { key: "publish",          label: "Publish immediately" },
            ].map(({ key, label }) => {
              const val = form[key as keyof typeof form] as boolean;
              return (
                <label key={key} className="flex items-center gap-3 cursor-pointer select-none group">
                  <div onClick={() => set(key, !val)}
                    className={`relative w-11 h-6 rounded-full transition-all duration-300 ${val ? "bg-orange-500" : "bg-slate-200"}`}>
                    <div className={`absolute top-0.5 left-0.5 w-5 h-5 rounded-full bg-white shadow-sm transition-all duration-300 ${val ? "translate-x-5" : "translate-x-0"}`} />
                  </div>
                  <span className="text-sm font-medium text-slate-700">{label}</span>
                </label>
              );
            })}
          </div>

          {/* Errors / success */}
          {error && (
            <div className="flex items-center gap-2 text-red-600 text-sm bg-red-50 border border-red-100 rounded-2xl px-5 py-3.5">
              <AlertCircle size={15} className="shrink-0" /> {error}
            </div>
          )}
          {createResult && (
            <div className="flex items-center gap-2 text-emerald-600 text-sm bg-emerald-50 border border-emerald-200 rounded-2xl px-5 py-3.5 font-semibold">
              <CheckCircle size={15} className="shrink-0" /> {createResult}
            </div>
          )}

          <button type="submit" disabled={creating || !countOk || countWarning}
            className="flex items-center gap-2.5 text-sm font-bold px-6 py-3 rounded-2xl text-white transition disabled:opacity-40 disabled:cursor-not-allowed"
            style={{
              background: "linear-gradient(135deg,#f97316,#ea580c)",
              boxShadow: "0 4px 18px rgba(249,115,22,0.3)",
            }}>
            {creating ? <Loader2 size={16} className="animate-spin" /> : <Plus size={16} />}
            {creating ? "Creating…" : "Create Exam"}
          </button>
        </form>
      </div>

      {/* ── Exam List ── */}
      <div className="bg-white rounded-3xl border border-slate-100 shadow-sm overflow-hidden">
        <div className="px-6 py-5 border-b border-slate-50 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-8 h-8 rounded-xl bg-slate-100 flex items-center justify-center">
              <ClipboardList size={15} className="text-slate-500" />
            </div>
            <div>
              <p className="font-bold text-slate-700 text-sm">All Exams</p>
              <p className="text-xs text-slate-400">{exams.length} created</p>
            </div>
          </div>
          <button onClick={load}
            className="flex items-center gap-1.5 text-xs font-semibold text-indigo-600 hover:text-indigo-800 bg-indigo-50 hover:bg-indigo-100 px-3 py-1.5 rounded-xl transition">
            <RefreshCw size={12} /> Refresh
          </button>
        </div>

        {exams.length === 0 ? (
          <div className="py-16 text-center">
            <div className="w-14 h-14 rounded-2xl bg-slate-100 mx-auto mb-4 flex items-center justify-center">
              <ClipboardList size={26} className="text-slate-300" />
            </div>
            <p className="text-slate-500 font-semibold text-sm">No exams yet</p>
            <p className="text-slate-300 text-xs mt-1">Create one using the form above</p>
          </div>
        ) : (
          <ul className="divide-y divide-slate-50">
            {exams.map((exam) => {
              const mins = Math.round(exam.durationSeconds / 60);
              return (
                <li key={exam.id} className="px-6 py-4 flex items-center gap-4 hover:bg-slate-50/70 transition group">
                  <div className="w-10 h-10 rounded-2xl bg-orange-50 flex items-center justify-center shrink-0 border border-orange-100">
                    <Timer size={18} className="text-orange-500" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <p className="text-sm font-bold text-slate-800">{exam.title}</p>
                    <div className="flex gap-1.5 mt-1.5 flex-wrap">
                      <span className="text-xs bg-slate-100 text-slate-600 px-2 py-0.5 rounded-lg font-medium">
                        {exam.questionCount} questions
                      </span>
                      <span className="flex items-center gap-1 text-xs bg-orange-50 text-orange-600 px-2 py-0.5 rounded-lg font-medium border border-orange-100">
                        <Timer size={10} /> {mins} min
                      </span>
                      <span className={`text-xs px-2 py-0.5 rounded-lg font-medium border ${
                        exam.published
                          ? "bg-emerald-50 text-emerald-600 border-emerald-100"
                          : "bg-slate-50 text-slate-400 border-slate-200"
                      }`}>
                        {exam.published ? "Published" : "Draft"}
                      </span>
                    </div>
                    {exam.description && (
                      <p className="text-xs text-slate-400 mt-1">{exam.description}</p>
                    )}
                  </div>
                  <div className="flex items-center gap-2 shrink-0">
                    <button onClick={() => togglePublish(exam)}
                      className="flex items-center gap-1.5 text-xs px-3 py-2 rounded-xl font-semibold border border-slate-200 text-slate-600 hover:bg-slate-100 transition">
                      {exam.published ? <><EyeOff size={12} /> Unpublish</> : <><Globe size={12} /> Publish</>}
                    </button>
                    <button onClick={() => handleDelete(exam.id)}
                      className="w-8 h-8 rounded-xl flex items-center justify-center text-slate-300 hover:text-red-500 hover:bg-red-50 transition opacity-0 group-hover:opacity-100">
                      <Trash2 size={15} />
                    </button>
                  </div>
                </li>
              );
            })}
          </ul>
        )}
      </div>
    </div>
  );
}
