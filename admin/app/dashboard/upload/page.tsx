"use client";
import { useEffect, useRef, useState } from "react";
import { api } from "@/lib/api";
import {
  Upload, FileText, CheckCircle, AlertCircle, Loader2,
  FolderOpen, RefreshCw, Trash2, Globe, EyeOff, Lock,
  Unlock, Sparkles, X, Save, ChevronDown, ChevronUp, CloudUpload,
} from "lucide-react";

interface Subject     { id: string; name: string }
interface UploadedDoc { id: string; title: string; fileName: string }
interface Document {
  id: string; title: string; fileName: string;
  docType: string; isPremium: boolean; published: boolean;
  subjectName: string | null; createdAt: string;
}
interface ExtractedOption  { id: string; text: string }
interface ExtractedQuestion {
  prompt: string; options: ExtractedOption[]; correctOptionId: string | null;
}
interface ExtractResult {
  ok: boolean; total: number; saved: number; message?: string;
  mcqCount?: number; qaCount?: number;
  questions: ExtractedQuestion[];
}

const DOCTYPE_OPTIONS = [
  { value: "notes",    label: "Notes",          color: "bg-blue-100 text-blue-700" },
  { value: "pyq",      label: "Previous Year Q", color: "bg-purple-100 text-purple-700" },
  { value: "syllabus", label: "Syllabus",         color: "bg-teal-100 text-teal-700" },
  { value: "book",     label: "Book",             color: "bg-orange-100 text-orange-700" },
  { value: "other",    label: "Other",            color: "bg-slate-100 text-slate-600" },
];

const docTypeColor: Record<string, string> = {
  notes: "bg-blue-100 text-blue-700", pyq: "bg-purple-100 text-purple-700",
  syllabus: "bg-teal-100 text-teal-700", book: "bg-orange-100 text-orange-700",
  other: "bg-slate-100 text-slate-600",
};

function Toggle({ checked, onChange, label }: { checked: boolean; onChange: (v: boolean) => void; label: string }) {
  return (
    <label className="flex items-center gap-3 cursor-pointer select-none group">
      <div
        onClick={() => onChange(!checked)}
        className={`relative w-11 h-6 rounded-full transition-all duration-300 ${checked ? "bg-indigo-600" : "bg-slate-200"}`}
      >
        <div className={`absolute top-0.5 left-0.5 w-5 h-5 rounded-full bg-white shadow-sm transition-all duration-300 ${checked ? "translate-x-5" : "translate-x-0"}`} />
      </div>
      <span className="text-sm font-medium text-slate-700 group-hover:text-slate-900">{label}</span>
    </label>
  );
}

export default function UploadPage() {
  const [subjects,    setSubjects]    = useState<Subject[]>([]);
  const [subjectId,   setSubjectId]   = useState("");
  const [docType,     setDocType]     = useState("notes");
  const [isPremium,   setIsPremium]   = useState(false);
  const [publish,     setPublish]     = useState(true);
  const [titlePrefix, setTitlePrefix] = useState("");
  const [files,       setFiles]       = useState<FileList | null>(null);
  const [dragging,    setDragging]    = useState(false);
  const [uploading,   setUploading]   = useState(false);
  const [result,      setResult]      = useState<{ count: number; documents: UploadedDoc[] } | null>(null);
  const [uploadError, setUploadError] = useState("");
  const [documents,   setDocuments]   = useState<Document[]>([]);
  const [docsError,   setDocsError]   = useState("");
  const [deleting,    setDeleting]    = useState<string | null>(null);
  const fileRef = useRef<HTMLInputElement>(null);

  // Extract MCQ
  const [extractingId,  setExtractingId]  = useState<string | null>(null);
  const [extractResult, setExtractResult] = useState<ExtractResult | null>(null);
  const [extractDoc,    setExtractDoc]    = useState<Document | null>(null);
  const [savingMcq,     setSavingMcq]     = useState(false);
  const [savedCount,    setSavedCount]    = useState<number | null>(null);
  const [expandedQ,     setExpandedQ]     = useState<number | null>(null);

  async function loadDocs() {
    try {
      const d = await api.get("/admin/documents");
      setDocuments(d.documents ?? []);
      setDocsError("");
    } catch (e: unknown) {
      setDocsError(e instanceof Error ? e.message : "Failed to load documents");
    }
  }

  useEffect(() => {
    api.get("/admin/subjects").then((d) => setSubjects(d.subjects ?? [])).catch(() => {});
    loadDocs();
  }, []);

  function onDrop(e: React.DragEvent) {
    e.preventDefault(); setDragging(false);
    const dropped = e.dataTransfer.files;
    if (dropped?.length) setFiles(dropped);
  }

  async function handleUpload(e: React.FormEvent) {
    e.preventDefault();
    if (!files?.length) return;
    setUploading(true); setUploadError(""); setResult(null);
    try {
      const form = new FormData();
      for (const file of Array.from(files)) form.append("files", file);
      if (subjectId) form.append("subjectId", subjectId);
      form.append("docType", docType);
      form.append("isPremium", String(isPremium));
      form.append("publish", String(publish));
      if (titlePrefix.trim()) form.append("titlePrefix", titlePrefix.trim());
      const data = await api.postForm("/admin/documents/bulk", form);
      setResult(data);
      if (fileRef.current) fileRef.current.value = "";
      setFiles(null);
      loadDocs();
    } catch (err: unknown) {
      setUploadError(err instanceof Error ? err.message : "Upload failed");
    } finally { setUploading(false); }
  }

  async function togglePublish(doc: Document) {
    try {
      await api.patch(`/admin/documents/${doc.id}/publish`, { published: !doc.published });
      loadDocs();
    } catch (err: unknown) { alert(err instanceof Error ? err.message : "Failed"); }
  }

  async function handleDelete(id: string) {
    if (!confirm("Delete this document? The file will also be removed from the server.")) return;
    setDeleting(id);
    try {
      await api.del(`/admin/documents/${id}`);
      setDocuments((prev) => prev.filter((d) => d.id !== id));
    } catch (err: unknown) { alert(err instanceof Error ? err.message : "Failed"); }
    finally { setDeleting(null); }
  }

  async function handleExtract(doc: Document) {
    setExtractingId(doc.id); setExtractResult(null);
    setExtractDoc(doc); setSavedCount(null); setExpandedQ(null);
    try {
      const res = await api.post(`/admin/documents/${doc.id}/extract-mcq`, { save: false });
      setExtractResult(res);
    } catch (err: unknown) {
      setExtractResult({ ok: false, total: 0, saved: 0, message: err instanceof Error ? err.message : "Extraction failed", questions: [] });
    } finally { setExtractingId(null); }
  }

  async function handleSaveMcq() {
    if (!extractDoc) return;
    setSavingMcq(true);
    try {
      const res = await api.post(`/admin/documents/${extractDoc.id}/extract-mcq`, {
        save: true, subject: extractDoc.subjectName ?? "General",
      });
      setSavedCount(res.saved ?? 0);
    } catch (err: unknown) { alert(err instanceof Error ? err.message : "Save failed"); }
    finally { setSavingMcq(false); }
  }

  const selectedDocType = DOCTYPE_OPTIONS.find((d) => d.value === docType);

  return (
    <div className="max-w-4xl mx-auto space-y-8">

      {/* ── Page Header ── */}
      <div>
        <div className="flex items-center gap-3 mb-1">
          <div className="w-10 h-10 rounded-2xl bg-indigo-600 flex items-center justify-center shadow-lg shadow-indigo-200">
            <Upload size={20} className="text-white" />
          </div>
          <div>
            <h1 className="text-2xl font-bold text-slate-800">Bulk PDF Upload</h1>
            <p className="text-slate-400 text-sm">Upload question papers → click Extract MCQ → save to question bank</p>
          </div>
        </div>
      </div>

      {/* ── Upload Card ── */}
      <div className="bg-white rounded-3xl border border-slate-100 shadow-sm shadow-slate-100 overflow-hidden">

        {/* Card header */}
        <div className="px-8 py-5 border-b border-slate-50 bg-gradient-to-r from-slate-50 to-white">
          <h2 className="font-semibold text-slate-700 text-base">Upload PDFs</h2>
          <p className="text-xs text-slate-400 mt-0.5">Select subject, type, then drag &amp; drop or click to pick files</p>
        </div>

        <form onSubmit={handleUpload} className="p-8 space-y-6">

          {/* Row 1 — Subject + Doc Type */}
          <div className="grid grid-cols-2 gap-5">
            {/* Subject */}
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-500 uppercase tracking-wide">Subject</label>
              <div className="relative">
                <select
                  value={subjectId}
                  onChange={(e) => setSubjectId(e.target.value)}
                  className="w-full appearance-none px-4 py-3 pr-10 border border-slate-200 rounded-2xl text-sm font-medium text-slate-700 bg-white focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition cursor-pointer hover:border-slate-300"
                >
                  <option value="">— No subject —</option>
                  {subjects.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}
                </select>
                <ChevronDown size={15} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-slate-400 pointer-events-none" />
              </div>
            </div>

            {/* Doc Type */}
            <div className="space-y-1.5">
              <label className="text-xs font-semibold text-slate-500 uppercase tracking-wide">Document Type</label>
              <div className="relative">
                <select
                  value={docType}
                  onChange={(e) => setDocType(e.target.value)}
                  className="w-full appearance-none px-4 py-3 pr-10 border border-slate-200 rounded-2xl text-sm font-medium text-slate-700 bg-white focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition cursor-pointer hover:border-slate-300"
                >
                  {DOCTYPE_OPTIONS.map((t) => (
                    <option key={t.value} value={t.value}>{t.label}</option>
                  ))}
                </select>
                <ChevronDown size={15} className="absolute right-3.5 top-1/2 -translate-y-1/2 text-slate-400 pointer-events-none" />
              </div>
              {selectedDocType && (
                <span className={`inline-block text-xs font-medium px-2.5 py-0.5 rounded-full ${selectedDocType.color}`}>
                  {selectedDocType.label}
                </span>
              )}
            </div>
          </div>

          {/* Row 2 — Title Prefix */}
          <div className="space-y-1.5">
            <label className="text-xs font-semibold text-slate-500 uppercase tracking-wide">
              Title Prefix <span className="text-slate-300 normal-case font-normal">— optional</span>
            </label>
            <input
              type="text"
              value={titlePrefix}
              onChange={(e) => setTitlePrefix(e.target.value)}
              placeholder='e.g. "Physics 2024" → becomes: Physics 2024 - filename.pdf'
              className="w-full px-4 py-3 border border-slate-200 rounded-2xl text-sm text-slate-700 placeholder:text-slate-300 focus:outline-none focus:ring-2 focus:ring-indigo-500 focus:border-transparent transition hover:border-slate-300"
            />
          </div>

          {/* Row 3 — Toggles */}
          <div className="flex gap-8 py-1">
            <Toggle checked={isPremium} onChange={setIsPremium} label="Premium (locked for students)" />
            <Toggle checked={publish}   onChange={setPublish}   label="Publish immediately" />
          </div>

          {/* Row 4 — Drop Zone */}
          <div
            onDragOver={(e) => { e.preventDefault(); setDragging(true); }}
            onDragLeave={() => setDragging(false)}
            onDrop={onDrop}
            onClick={() => fileRef.current?.click()}
            className={`relative border-2 border-dashed rounded-2xl p-10 text-center cursor-pointer transition-all duration-200 ${
              dragging
                ? "border-indigo-400 bg-indigo-50 scale-[1.01]"
                : files?.length
                  ? "border-emerald-300 bg-emerald-50"
                  : "border-slate-200 bg-slate-50 hover:border-indigo-300 hover:bg-indigo-50/40"
            }`}
          >
            {files?.length ? (
              <div className="flex flex-col items-center gap-2">
                <div className="w-14 h-14 rounded-2xl bg-emerald-100 flex items-center justify-center mb-1">
                  <CheckCircle size={28} className="text-emerald-500" />
                </div>
                <p className="font-bold text-slate-700 text-base">
                  {files.length} file{files.length > 1 ? "s" : ""} ready
                </p>
                <p className="text-xs text-slate-400 max-w-sm truncate">
                  {Array.from(files).map((f) => f.name).join(" · ")}
                </p>
                <button
                  type="button"
                  onClick={(e) => { e.stopPropagation(); setFiles(null); if (fileRef.current) fileRef.current.value = ""; }}
                  className="mt-1 text-xs text-slate-400 hover:text-red-500 transition flex items-center gap-1"
                >
                  <X size={11} /> Clear selection
                </button>
              </div>
            ) : (
              <div className="flex flex-col items-center gap-2">
                <div className={`w-14 h-14 rounded-2xl flex items-center justify-center mb-1 transition-colors ${dragging ? "bg-indigo-100" : "bg-slate-100"}`}>
                  <CloudUpload size={28} className={dragging ? "text-indigo-500" : "text-slate-400"} />
                </div>
                <p className="font-semibold text-slate-600">
                  {dragging ? "Drop files here" : "Drag & drop PDFs here"}
                </p>
                <p className="text-xs text-slate-400">or <span className="text-indigo-500 font-medium">click to browse</span></p>
                <p className="text-xs text-slate-300 mt-1">PDF only · Max 50 files · 25 MB each</p>
              </div>
            )}
          </div>
          <input ref={fileRef} type="file" accept=".pdf" multiple className="hidden"
            onChange={(e) => setFiles(e.target.files)} />

          {/* Error */}
          {uploadError && (
            <div className="flex items-center gap-2.5 text-red-600 text-sm bg-red-50 border border-red-100 rounded-2xl px-5 py-3.5">
              <AlertCircle size={16} className="shrink-0" />
              <span>{uploadError}</span>
            </div>
          )}

          {/* Upload Button */}
          <button
            type="submit"
            disabled={uploading || !files?.length}
            className="w-full flex items-center justify-center gap-2.5 py-3.5 rounded-2xl text-sm font-bold transition-all duration-200 disabled:opacity-40 disabled:cursor-not-allowed"
            style={{
              background: uploading || !files?.length
                ? "#e2e8f0"
                : "linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%)",
              color: uploading || !files?.length ? "#94a3b8" : "#fff",
              boxShadow: uploading || !files?.length ? "none" : "0 4px 20px rgba(99,102,241,0.35)",
            }}
          >
            {uploading
              ? <><Loader2 size={17} className="animate-spin" /> Uploading…</>
              : <><Upload size={17} /> Upload {files?.length ? `${files.length} PDF${files.length > 1 ? "s" : ""}` : "PDFs"}</>}
          </button>
        </form>
      </div>

      {/* Upload Success */}
      {result && (
        <div className="bg-emerald-50 border border-emerald-200 rounded-2xl p-5">
          <div className="flex items-center gap-2 font-bold text-emerald-700 mb-3">
            <CheckCircle size={18} /> {result.count} document{result.count !== 1 ? "s" : ""} uploaded successfully
          </div>
          <div className="flex flex-wrap gap-2">
            {result.documents.map((d) => (
              <span key={d.id} className="flex items-center gap-1.5 text-xs bg-emerald-100 text-emerald-700 px-3 py-1.5 rounded-xl font-medium">
                <FileText size={11} /> {d.title}
              </span>
            ))}
          </div>
        </div>
      )}

      {/* ── Extract MCQ Panel ── */}
      {extractDoc && (
        <div className="bg-white rounded-3xl border border-violet-200 shadow-sm overflow-hidden">
          <div className="px-6 py-4 bg-gradient-to-r from-violet-50 to-white border-b border-violet-100 flex items-center justify-between">
            <div className="flex items-center gap-2.5">
              <div className="w-8 h-8 rounded-xl bg-violet-100 flex items-center justify-center">
                <Sparkles size={15} className="text-violet-600" />
              </div>
              <div>
                <p className="font-bold text-violet-800 text-sm">MCQ Extraction</p>
                <p className="text-xs text-violet-500 truncate max-w-xs">{extractDoc.title}</p>
              </div>
            </div>
            <button onClick={() => { setExtractDoc(null); setExtractResult(null); setSavedCount(null); }}
              className="w-7 h-7 rounded-lg bg-violet-100 hover:bg-violet-200 flex items-center justify-center transition text-violet-500">
              <X size={14} />
            </button>
          </div>

          {extractingId === extractDoc.id ? (
            <div className="py-16 flex flex-col items-center gap-4 text-violet-600">
              <Loader2 size={36} className="animate-spin" />
              <p className="text-sm font-semibold">Reading PDF and detecting MCQ questions…</p>
              <p className="text-xs text-slate-400">This may take a few seconds</p>
            </div>
          ) : extractResult ? (
            <div className="p-6">
              {!extractResult.ok || extractResult.total === 0 ? (
                <div className="flex items-start gap-4 bg-amber-50 border border-amber-100 rounded-2xl p-5">
                  <AlertCircle size={20} className="text-amber-500 mt-0.5 shrink-0" />
                  <div>
                    <p className="font-bold text-amber-800 mb-1">No questions detected</p>
                    <p className="text-sm text-amber-700 mb-3">{extractResult.message}</p>
                    <p className="text-xs font-semibold text-amber-600 mb-2">Your PDF must follow this format:</p>
                    <pre className="text-xs bg-amber-100 rounded-xl p-4 text-amber-800 leading-relaxed">{`1. Which planet is closest to the Sun?
   (a) Venus  (b) Mercury  (c) Mars  (d) Earth
   Answer: (b)

2. Capital of India is?
   A) Mumbai  B) Delhi  C) Pune  D) Chennai
   Ans: B`}</pre>
                  </div>
                </div>
              ) : (
                <>
                  {extractResult.qaCount! > 0 && extractResult.mcqCount === 0 && (
                    <div className="mb-4 flex items-start gap-3 bg-amber-50 border border-amber-200 rounded-2xl px-4 py-3">
                      <AlertCircle size={16} className="text-amber-500 shrink-0 mt-0.5" />
                      <div className="text-xs text-amber-700">
                        <strong>Q&amp;A format detected</strong> — Your PDF has direct answers (no A/B/C/D options).
                        Questions are saved with the answer as option A. You can add more options in the <strong>MCQ Questions</strong> page.
                      </div>
                    </div>
                  )}
                  <div className="flex items-center justify-between mb-5">
                    <div className="flex items-center gap-2">
                      <span className="w-8 h-8 rounded-xl bg-violet-100 flex items-center justify-center">
                        <CheckCircle size={15} className="text-violet-600" />
                      </span>
                      <span className="font-bold text-slate-700">
                        {extractResult.total} question{extractResult.total !== 1 ? "s" : ""} detected
                        {extractResult.mcqCount! > 0 && <span className="ml-2 text-xs font-normal text-slate-400">({extractResult.mcqCount} MCQ · {extractResult.qaCount} Q&amp;A)</span>}
                      </span>
                    </div>
                    {savedCount !== null ? (
                      <div className="flex items-center gap-2 text-sm text-emerald-700 bg-emerald-50 border border-emerald-200 rounded-xl px-4 py-2 font-semibold">
                        <CheckCircle size={14} /> {savedCount} saved to Question Bank
                      </div>
                    ) : (
                      <button onClick={handleSaveMcq} disabled={savingMcq}
                        className="flex items-center gap-2 text-sm font-bold px-5 py-2.5 rounded-xl transition disabled:opacity-50 text-white"
                        style={{ background: "linear-gradient(135deg,#7c3aed,#4f46e5)", boxShadow: "0 4px 14px rgba(124,58,237,0.3)" }}>
                        {savingMcq ? <Loader2 size={14} className="animate-spin" /> : <Save size={14} />}
                        {savingMcq ? "Saving…" : "Save All to Question Bank"}
                      </button>
                    )}
                  </div>
                  <div className="space-y-2 max-h-96 overflow-y-auto pr-1">
                    {extractResult.questions.map((q, idx) => (
                      <div key={idx} className="border border-slate-100 rounded-2xl overflow-hidden bg-slate-50/50 hover:bg-white transition">
                        <button
                          onClick={() => setExpandedQ(expandedQ === idx ? null : idx)}
                          className="w-full flex items-start gap-3 px-4 py-3.5 text-left"
                        >
                          <span className="text-xs font-bold bg-violet-100 text-violet-600 rounded-lg px-2.5 py-1 shrink-0">Q{idx + 1}</span>
                          <span className="text-sm text-slate-700 flex-1 leading-snug font-medium">{q.prompt}</span>
                          {q.correctOptionId && (
                            <span className="text-xs bg-emerald-100 text-emerald-700 px-2.5 py-1 rounded-lg font-bold shrink-0">
                              Ans: {q.correctOptionId.toUpperCase()}
                            </span>
                          )}
                          {expandedQ === idx
                            ? <ChevronUp size={14} className="text-slate-400 shrink-0 mt-1" />
                            : <ChevronDown size={14} className="text-slate-400 shrink-0 mt-1" />}
                        </button>
                        {expandedQ === idx && (
                          <div className="px-4 pb-4 grid grid-cols-2 gap-2">
                            {q.options.map((opt) => (
                              <div key={opt.id}
                                className={`flex items-center gap-2 text-xs px-3 py-2.5 rounded-xl font-medium ${
                                  opt.id === q.correctOptionId
                                    ? "bg-emerald-50 text-emerald-700 border border-emerald-200"
                                    : "bg-white text-slate-600 border border-slate-100"
                                }`}>
                                <span className="font-bold uppercase w-4 shrink-0">{opt.id})</span>
                                {opt.text}
                              </div>
                            ))}
                          </div>
                        )}
                      </div>
                    ))}
                  </div>
                </>
              )}
            </div>
          ) : null}
        </div>
      )}

      {/* ── All Documents ── */}
      <div className="bg-white rounded-3xl border border-slate-100 shadow-sm shadow-slate-100 overflow-hidden">
        <div className="px-6 py-5 border-b border-slate-50 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <div className="w-8 h-8 rounded-xl bg-slate-100 flex items-center justify-center">
              <FileText size={15} className="text-slate-500" />
            </div>
            <div>
              <h2 className="font-bold text-slate-700 text-sm">All Documents</h2>
              <p className="text-xs text-slate-400">{documents.length} uploaded</p>
            </div>
          </div>
          <button onClick={loadDocs}
            className="flex items-center gap-1.5 text-xs font-semibold text-indigo-600 hover:text-indigo-800 bg-indigo-50 hover:bg-indigo-100 px-3 py-1.5 rounded-xl transition">
            <RefreshCw size={12} /> Refresh
          </button>
        </div>

        {docsError && (
          <div className="m-5 flex items-center gap-2 text-red-600 text-sm bg-red-50 border border-red-100 rounded-2xl px-5 py-3.5">
            <AlertCircle size={14} /> {docsError}
          </div>
        )}

        {documents.length === 0 && !docsError ? (
          <div className="py-16 text-center">
            <div className="w-14 h-14 rounded-2xl bg-slate-100 mx-auto mb-4 flex items-center justify-center">
              <FolderOpen size={26} className="text-slate-300" />
            </div>
            <p className="text-slate-400 font-medium text-sm">No documents yet</p>
            <p className="text-slate-300 text-xs mt-1">Upload PDFs using the form above</p>
          </div>
        ) : (
          <ul className="divide-y divide-slate-50">
            {documents.map((doc) => (
              <li key={doc.id} className="px-6 py-4 flex items-center gap-4 hover:bg-slate-50/70 transition group">
                {/* PDF icon */}
                <div className="w-10 h-10 rounded-2xl bg-red-50 flex items-center justify-center shrink-0 border border-red-100">
                  <FileText size={18} className="text-red-400" />
                </div>

                {/* Info */}
                <div className="flex-1 min-w-0">
                  <p className="text-sm font-bold text-slate-800 truncate">{doc.title}</p>
                  <div className="flex flex-wrap gap-1.5 mt-1.5 items-center">
                    {doc.subjectName && (
                      <span className="text-xs bg-slate-100 text-slate-500 px-2 py-0.5 rounded-lg font-medium">{doc.subjectName}</span>
                    )}
                    <span className={`text-xs px-2 py-0.5 rounded-lg capitalize font-medium ${docTypeColor[doc.docType] ?? docTypeColor.other}`}>
                      {DOCTYPE_OPTIONS.find(d => d.value === doc.docType)?.label ?? doc.docType}
                    </span>
                    {doc.isPremium ? (
                      <span className="flex items-center gap-1 text-xs bg-amber-50 text-amber-600 px-2 py-0.5 rounded-lg font-medium border border-amber-100">
                        <Lock size={9} /> Premium
                      </span>
                    ) : (
                      <span className="flex items-center gap-1 text-xs bg-emerald-50 text-emerald-600 px-2 py-0.5 rounded-lg font-medium border border-emerald-100">
                        <Unlock size={9} /> Free
                      </span>
                    )}
                    <span className={`text-xs px-2 py-0.5 rounded-lg font-medium border ${
                      doc.published
                        ? "bg-emerald-50 text-emerald-600 border-emerald-100"
                        : "bg-slate-50 text-slate-400 border-slate-200"
                    }`}>
                      {doc.published ? "Published" : "Draft"}
                    </span>
                  </div>
                </div>

                {/* Actions */}
                <div className="flex items-center gap-2 shrink-0">
                  <button
                    onClick={() => handleExtract(doc)}
                    disabled={extractingId === doc.id}
                    title="Extract MCQ questions from this PDF"
                    className="flex items-center gap-1.5 text-xs px-3 py-2 rounded-xl font-semibold bg-violet-50 text-violet-600 border border-violet-200 hover:bg-violet-100 transition disabled:opacity-50"
                  >
                    {extractingId === doc.id
                      ? <Loader2 size={12} className="animate-spin" />
                      : <Sparkles size={12} />}
                    Extract MCQ
                  </button>
                  <button onClick={() => togglePublish(doc)}
                    className="flex items-center gap-1.5 text-xs px-3 py-2 rounded-xl font-semibold border border-slate-200 text-slate-600 hover:bg-slate-100 hover:border-slate-300 transition">
                    {doc.published ? <><EyeOff size={12} /> Unpublish</> : <><Globe size={12} /> Publish</>}
                  </button>
                  <button onClick={() => handleDelete(doc.id)} disabled={deleting === doc.id}
                    className="w-8 h-8 rounded-xl flex items-center justify-center text-slate-300 hover:text-red-500 hover:bg-red-50 transition opacity-0 group-hover:opacity-100 disabled:opacity-50">
                    {deleting === doc.id ? <Loader2 size={14} className="animate-spin" /> : <Trash2 size={14} />}
                  </button>
                </div>
              </li>
            ))}
          </ul>
        )}
      </div>
    </div>
  );
}
