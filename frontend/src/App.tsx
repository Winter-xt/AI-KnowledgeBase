import { ClipboardList, Database, MessageSquareText, ShieldCheck } from 'lucide-react';

const navigation = [
  { label: '知识库', icon: Database },
  { label: 'AI 问答工作台', icon: MessageSquareText },
  { label: '审计日志', icon: ClipboardList }
];

export function App() {
  return (
    <div className="min-h-screen bg-slate-50 text-slate-900">
      <aside className="fixed inset-y-0 left-0 w-64 border-r border-slate-200 bg-white">
        <div className="flex h-16 items-center gap-3 border-b border-slate-200 px-5">
          <ShieldCheck className="h-6 w-6 text-emerald-700" />
          <div>
            <div className="text-sm font-semibold">安全生产 AI 知识库</div>
            <div className="text-xs text-slate-500">Harness Console</div>
          </div>
        </div>
        <nav className="space-y-1 p-3">
          {navigation.map((item) => (
            <button
              key={item.label}
              className="flex w-full items-center gap-3 rounded-md px-3 py-2 text-left text-sm font-medium text-slate-700 hover:bg-slate-100"
              type="button"
            >
              <item.icon className="h-4 w-4" />
              {item.label}
            </button>
          ))}
        </nav>
      </aside>

      <div className="pl-64">
        <header className="flex h-16 items-center justify-between border-b border-slate-200 bg-white px-6">
          <div>
            <h1 className="text-base font-semibold">企业安全生产知识治理控制台</h1>
            <p className="text-xs text-slate-500">Phase 1 项目骨架已就绪</p>
          </div>
        </header>

        <main className="p-6">
          <section className="grid gap-4 md:grid-cols-3">
            <Panel title="知识库页面" description="文件上传、文档列表、向量化状态将在 Phase 5 接入。" />
            <Panel title="AI 问答工作台" description="POST SSE 流式问答和 Harness 状态将在 Phase 5 接入。" />
            <Panel title="审计日志看板" description="按租户和用户查询审计日志将在 Phase 5 接入。" />
          </section>
        </main>
      </div>
    </div>
  );
}

function Panel({ title, description }: { title: string; description: string }) {
  return (
    <article className="rounded-md border border-slate-200 bg-white p-4">
      <h2 className="text-sm font-semibold">{title}</h2>
      <p className="mt-2 text-sm leading-6 text-slate-600">{description}</p>
    </article>
  );
}
