import Sidebar from "@/components/Sidebar";

export default function DashboardLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="flex h-screen overflow-hidden bg-slate-50">
      {/* Sidebar: fixed height, never scrolls with content */}
      <div className="flex-shrink-0 w-64 h-screen overflow-y-auto">
        <Sidebar />
      </div>
      {/* Main: scrolls independently */}
      <main className="flex-1 h-screen overflow-y-auto p-8 bg-slate-50">
        {children}
      </main>
    </div>
  );
}
