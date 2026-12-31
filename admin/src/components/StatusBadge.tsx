const colors: Record<string, string> = {
  pending: 'bg-amber-100 text-amber-800',
  accepted: 'bg-blue-100 text-blue-800',
  on_the_way: 'bg-indigo-100 text-indigo-800',
  arrived: 'bg-violet-100 text-violet-800',
  delivered: 'bg-emerald-100 text-emerald-800',
  rejected: 'bg-rose-100 text-rose-800',
  cancelled: 'bg-slate-200 text-slate-700',
  available: 'bg-emerald-100 text-emerald-800',
  busy: 'bg-amber-100 text-amber-800',
  offline: 'bg-slate-200 text-slate-700',
}

export function StatusBadge({ value }: { value: string }) {
  return (
    <span className={`rounded-full px-2 py-0.5 text-xs font-medium ${colors[value] ?? 'bg-slate-100'}`}>
      {value.replace(/_/g, ' ')}
    </span>
  )
}
