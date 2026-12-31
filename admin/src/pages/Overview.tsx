import { StatCard } from '../components/StatCard'
import { useAsync } from '../hooks/useAsync'
import { getSummary } from '../services/reports'

export function Overview() {
  const { data, error, loading } = useAsync(getSummary, [])
  if (loading) return <p className="text-slate-500">Loading…</p>
  if (error) return <p className="text-rose-600">{error}</p>
  if (!data) return null
  return (
    <div>
      <h2 className="mb-6 text-2xl font-semibold text-slate-900">Overview</h2>
      <div className="grid grid-cols-2 gap-4 lg:grid-cols-3">
        <StatCard label="Total bookings" value={data.total} />
        <StatCard label="Pending" value={data.pending} />
        <StatCard label="Delivered" value={data.delivered} />
        <StatCard label="Cancelled" value={data.cancelled} />
        <StatCard label="Revenue (delivered)" value={`₹ ${data.revenue.toFixed(2)}`} />
        <StatCard label="Busy tankers" value={data.activeTankers} />
      </div>
    </div>
  )
}
