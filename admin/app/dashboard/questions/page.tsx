"use client";
import { useEffect, useState } from "react";
import { api } from "@/lib/api";
import {
  HelpCircle, FileSpreadsheet, Loader2, CheckCircle, AlertCircle,
  Trash2, RefreshCw, Tag, Search, ChevronDown, ChevronUp,
  BookOpen, Sparkles, AlertTriangle, X,
} from "lucide-react";

interface Option   { id: string; text: string }
interface Question {
  id: string; prompt: string; options: Option[];
  correctOptionId: string; subject: string; source: string;
  topic: string; difficulty: string;
}

const CSV_SAMPLE =
`prompt,optionA,optionB,optionC,optionD,correct,subject,topic,difficulty
What is the capital of India?,Mumbai,New Delhi,Kolkata,Chennai,b,GK,Geography,easy
Which planet is the Red Planet?,Venus,Mars,Jupiter,Saturn,b,Science,Planets,easy
Who wrote Hamlet?,Dickens,Shakespeare,Austen,Twain,b,English,Literature,medium`;

const diffColor: Record<string, string> = {
  easy:   "bg-emerald-50 text-emerald-600 border-emerald-100",
  medium: "bg-orange-50 text-orange-600 border-orange-100",
  hard:   "bg-red-50 text-red-500 border-red-100",
};

export default function QuestionsPage() {
  const [questions,    setQuestions]    = useState<Question[]>([]);
  const [total,        setTotal]        = useState(0);
  const [csv,          setCsv]          = useState(CSV_SAMPLE);
  const [importing,    setImporting]    = useState(false);
  const [importResult, setImportResult] = useState<{ imported: number; errors: { row: number; message: string }[] } | null>(null);
  const [error,        setError]        = useState("");
  const [deleting,     setDeleting]     = useState<string | null>(null);
  const [search,       setSearch]       = useState("");
  const [expandedId,   setExpandedId]   = useState<string | null>(null);
  const [clearing,     setClearing]     = useState<"broken"|"all"|null>(null);
  const [clearResult,  setClearResult]  = useState("");

  async function load(q = "") {
    try {
      const url = q ? `/admin/questions?limit=500&search=${encodeURIComponent(q)}` : "/admin/questions?limit=500";
      const d = await api.get(url);
      setQuestions(d.questions ?? []);
      setTotal(d.total ?? d.questions?.length ?? 0);
      setError("");
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : "Failed to load");
    }
  }

  useEffect(() => { load(); }, []);

  // Debounced search
  useEffect(() => {
    const t = setTimeout(() => load(search), 300);
    return () => clearTimeout(t);
  }, [search]);

  async function handleImport(e: React.FormEvent) {
    e.preventDefault();
    setImporting(true); setError(""); setImportResult(null);
    try {
      const data = await api.postText("/admin/questions/import", csv);
      setImportResult(data);
      load(search);
    } catch (err: unknown) {
      setError(err instanceof Error ? err.message : "Import failed");
    } finally { setImporting(false); }
  }

  async function handleDelete(id: string) {
    if (!confirm("Delete this question?")) return;
    setDeleting(id);
    try {
      await api.del(`/admin/questions/${id}`);
      setQuestions((prev) => prev.filter((q) => q.id !== id));
      setTotal((t) => t - 1);
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : "Delete failed");
    } finally { setDeleting(null); }
  }

  async function handleClear(type: "broken" | "all") {
    const msg = type === "all"
      ? `Delete ALL ${total} questions? This cannot be undone.`
      : "Delete all broken/invalid questions from the bank?";
    if (!confirm(msg)) return;
    setClearing(type);
    setClearResult("");
    try {
      const res = await api.del(`/admin/questions/${type}`);
      setClearResult(`Deleted ${res.deleted} question${res.deleted !== 1 ? "s" : ""}`);
      load(search);
    } catch (err: unknown) {
      alert(err instanceof Error ? err.message : "Failed");
    } finally { setClearing(null); }
  }

  const brokenCount = questions.filter((q) =>
    !q.options?.length || q.options.every((o) => !o.text) || q.prompt.length < 15
  ).length;

  return (
    <div className="max-w-4xl mx-auto space-y-8">

      {/* Header */}
      <div className="flex items-center gap-3">
        <div className="w-10 h-10 rounded-2xl bg-indigo-600 flex items-center justify-center shadow-lg shadow-indigo-200">
          <HelpCircle size={20} className="text-white" />
        </div>
        <div>
          <h1 className="text-2xl font-bold text-slate-800">MCQ Question Bank</h1>
          <p className="text-slate-400 text-sm">
            <span className="font-semibold text-indigo-600">{total}</span> questions total · Import CSV or extract from PDF
          </p>
        </div>
      </div>

      {/* Broken questions warning */}
      {brokenCount > 0 && (
        <div className="flex items-center justify-between bg-amber-50 border border-amber-200 rounded-2xl px-5 py-4">
          <div className="flex items-center gap-3">
            <AlertTriangle size={18} className="text-amber-500 shrink-0" />
            <div>
              <p className="text-sm font-bold text-amber-800">
                {brokenCount} broken question{brokenCount > 1 ? "s" : ""} detected
              </p>
              <p className="text-xs text-amber-600">Questions with missing options or very short prompts</p>
            </div>
          </div>
          <button
            onClick={() => handleClear("broken")}
            disabled={clearing === "broken"}
            className="flex items-center gap-1.5 text-xs font-bold px-4 py-2 rounded-xl bg-amber-100 text-amber-700 hover:bg-amber-200 border border-amber-200 transition disabled:opacity-50"
          >
            {clearing === "broken" ? <Loader2 size={12} className="animate-spin" /> : <Trash2 size={12} />}
            Delete Broken
          </button>
        </div>
      )}

      {clearResult && (
        <div className="flex items-center gap-2 bg-emerald-50 border border-emerald-200 rounded-2xl px-5 py-3 text-sm text-emerald-700 font-semibold">
          <CheckCircle size={15} /> {clearResult}
          <button onClick={() => setClearResult("")} className="ml-auto"><X size={14} /></button>
        </div>
      )}

      {/* CSV Import */}
      <div className="bg-white rounded-3xl border border-slate-100 shadow-sm overflow-hidden">
        <div className="px-6 py-5 border-b border-slate-50 bg-gradient-to-r from-slate-50 to-white">
          <div className="flex items-center gap-2.5">
            <div className="w-8 h-8 rounded-xl bg-indigo-100 flex items-center justify-center">
              <FileSpreadsheet size={15} className="text-indigo-600" />
            </div>
            <div>
              <p className="font-bold text-slate-700 text-sm">Import from CSV</p>
              <p className="text-xs text-slate-400">
                Columns: <code className="bg-slate-100 px-1.5 py-0.5 rounded text-slate-600 text-xs">
                  prompt, optionA–D, correct (a/b/c/d), subject, topic, difficulty
                </code>
              </p>
            </div>
          </div>
        </div>
        <form onSubmit={handleImport} className="p-6 space-y-4">
          <textarea value={csv} onChange={(e) => setCsv(e.target.value)} rows={7}
            className="w-full font-mono text-xs border border-slate-200 rounded-2xl px-4 py-3 focus:outline-none focus:ring-2 focus:ring-indigo-500 resize-y bg-slate-50 text-slate-700" />

          {error && (
            <div className="flex items-center gap-2 text-red-600 text-sm bg-red-50 border border-red-100 rounded-2xl px-4 py-3">
              <AlertCircle size={14} className="shrink-0" /> {error}
            </div>
          )}
          {importResult && (
            <div className="bg-emerald-50 border border-emerald-200 rounded-2xl px-5 py-4 text-sm">
              <div className="flex items-center gap-2 text-emerald-700 font-bold mb-1">
                <CheckCircle size={15} /> Imported {importResult.imported} questions
              </div>
              {importResult.errors.length > 0 && (
                <ul className="text-red-600 space-y-0.5 ml-5 mt-1">
                  {importResult.errors.map((e) => (
                    <li key={e.row} className="text-xs">Row {e.row}: {e.message}</li>
                  ))}
                </ul>
              )}
            </div>
          )}

          <div className="flex items-center gap-3">
            <button type="submit" disabled={importing}
              className="flex items-center gap-2 text-sm font-bold px-5 py-2.5 rounded-xl text-white transition disabled:opacity-50"
              style={{ background: "linear-gradient(135deg,#4f46e5,#7c3aed)", boxShadow: "0 4px 14px rgba(99,102,241,0.3)" }}>
              {importing ? <Loader2 size={14} className="animate-spin" /> : <FileSpreadsheet size={14} />}
              {importing ? "Importing…" : "Import CSV"}
            </button>
            <p className="text-xs text-slate-400">or use <strong>Bulk PDF Upload</strong> → Extract MCQ to add questions</p>
          </div>
        </form>
      </div>

      {/* Question Bank */}
      <div className="bg-white rounded-3xl border border-slate-100 shadow-sm overflow-hidden">
        <div className="px-6 py-5 border-b border-slate-50 flex items-center gap-4">
          <div className="flex items-center gap-3 flex-1">
            <div className="w-8 h-8 rounded-xl bg-slate-100 flex items-center justify-center">
              <BookOpen size={15} className="text-slate-500" />
            </div>
            <div>
              <p className="font-bold text-slate-700 text-sm">Question Bank</p>
              <p className="text-xs text-slate-400">
                Showing {questions.length} of {total} · Click any question to see options
              </p>
            </div>
          </div>

          {/* Search */}
          <div className="relative w-56">
            <Search size={13} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" />
            <input
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              placeholder="Search questions…"
              className="w-full pl-8 pr-3 py-2 text-xs border border-slate-200 rounded-xl focus:outline-none focus:ring-2 focus:ring-indigo-500 bg-white"
            />
          </div>

          <div className="flex items-center gap-2">
            <button onClick={() => load(search)}
              className="flex items-center gap-1.5 text-xs font-semibold text-indigo-600 bg-indigo-50 hover:bg-indigo-100 px-3 py-1.5 rounded-xl transition">
              <RefreshCw size={12} /> Refresh
            </button>
            <button onClick={() => handleClear("all")} disabled={clearing === "all" || total === 0}
              className="flex items-center gap-1.5 text-xs font-semibold text-red-500 bg-red-50 hover:bg-red-100 px-3 py-1.5 rounded-xl transition disabled:opacity-40 border border-red-100">
              {clearing === "all" ? <Loader2 size={12} className="animate-spin" /> : <Trash2 size={12} />}
              Clear All
            </button>
          </div>
        </div>

        {questions.length === 0 ? (
          <div className="py-16 text-center">
            <div className="w-14 h-14 rounded-2xl bg-slate-100 mx-auto mb-4 flex items-center justify-center">
              <Sparkles size={26} className="text-slate-300" />
            </div>
            <p className="text-slate-500 font-semibold text-sm">No questions yet</p>
            <p className="text-slate-300 text-xs mt-1">Import CSV above or use PDF → Extract MCQ</p>
          </div>
        ) : (
          <ul className="divide-y divide-slate-50">
            {questions.map((q, idx) => {
              const isBroken = !q.options?.length || q.options.every((o) => !o.text) || q.prompt.length < 15;
              const isExpanded = expandedId === q.id;
              const correctOpt = q.options?.find((o) => o.id === q.correctOptionId);
              return (
                <li key={q.id} className={`hover:bg-slate-50/70 transition ${isBroken ? "bg-amber-50/30" : ""}`}>
                  <button
                    onClick={() => setExpandedId(isExpanded ? null : q.id)}
                    className="w-full px-6 py-4 flex items-start gap-4 text-left"
                  >
                    {/* Index */}
                    <span className="text-xs font-bold text-slate-400 w-7 shrink-0 mt-0.5 text-right">{idx + 1}</span>

                    {/* Prompt */}
                    <div className="flex-1 min-w-0">
                      <p className={`text-sm font-semibold leading-snug ${isBroken ? "text-amber-700" : "text-slate-800"}`}>
                        {q.prompt}
                      </p>
                      <div className="flex flex-wrap gap-1.5 mt-1.5 items-center">
                        {q.subject && (
                          <span className="text-xs bg-indigo-50 text-indigo-600 px-2 py-0.5 rounded-lg font-medium border border-indigo-100">
                            {q.subject}
                          </span>
                        )}
                        {q.topic && (
                          <span className="flex items-center gap-1 text-xs bg-slate-100 text-slate-500 px-2 py-0.5 rounded-lg">
                            <Tag size={9} /> {q.topic}
                          </span>
                        )}
                        <span className={`text-xs px-2 py-0.5 rounded-lg font-medium border ${diffColor[q.difficulty] ?? "bg-slate-100 text-slate-500 border-slate-200"}`}>
                          {q.difficulty || "medium"}
                        </span>
                        {q.options?.length === 1 && (
                          <span className="text-xs bg-amber-100 text-amber-600 px-2 py-0.5 rounded-lg font-medium border border-amber-200">
                            Q&A only
                          </span>
                        )}
                        {isBroken && (
                          <span className="text-xs bg-red-50 text-red-500 px-2 py-0.5 rounded-lg font-medium border border-red-100">
                            ⚠ broken
                          </span>
                        )}
                        {correctOpt && !isBroken && (
                          <span className="text-xs bg-emerald-50 text-emerald-600 px-2 py-0.5 rounded-lg font-medium border border-emerald-100">
                            Ans: {q.correctOptionId?.toUpperCase()} — {correctOpt.text.slice(0, 30)}
                          </span>
                        )}
                      </div>
                    </div>

                    {/* Expand icon */}
                    <div className="shrink-0 mt-0.5 text-slate-400">
                      {isExpanded ? <ChevronUp size={14} /> : <ChevronDown size={14} />}
                    </div>
                  </button>

                  {/* Expanded options */}
                  {isExpanded && (
                    <div className="px-6 pb-4 ml-11">
                      {q.options?.length ? (
                        <div className="grid grid-cols-2 gap-2 mb-3">
                          {q.options.map((opt) => (
                            <div key={opt.id}
                              className={`flex items-center gap-2 text-xs px-3 py-2 rounded-xl font-medium border ${
                                opt.id === q.correctOptionId
                                  ? "bg-emerald-50 text-emerald-700 border-emerald-200"
                                  : "bg-white text-slate-600 border-slate-100"
                              }`}>
                              <span className="font-bold uppercase w-4 shrink-0">{opt.id})</span>
                              {opt.text}
                              {opt.id === q.correctOptionId && <CheckCircle size={11} className="ml-auto text-emerald-500 shrink-0" />}
                            </div>
                          ))}
                        </div>
                      ) : (
                        <p className="text-xs text-slate-400 italic mb-3">No options — add via CSV import</p>
                      )}
                      {q.source && (
                        <p className="text-xs text-slate-400 mb-3">Source: {q.source}</p>
                      )}
                      <button onClick={() => handleDelete(q.id)} disabled={deleting === q.id}
                        className="flex items-center gap-1.5 text-xs text-red-500 hover:text-red-700 font-semibold transition disabled:opacity-50">
                        {deleting === q.id ? <Loader2 size={12} className="animate-spin" /> : <Trash2 size={12} />}
                        Delete this question
                      </button>
                    </div>
                  )}
                </li>
              );
            })}
          </ul>
        )}
      </div>
    </div>
  );
}
