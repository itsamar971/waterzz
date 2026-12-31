import { useState } from 'react'
import { StatusBadge } from '../components/StatusBadge'
import { useAsync } from '../hooks/useAsync'
import { listBookings, setBookingStatus } from '../services/bookings'
import { downloadCsv, toCsv } from '../services/reports'
import type { BookingStatus } from '../types/database'

const statuses: (BookingStatus | 'all')[] = ['all', 'pending', 'accepted', 'on_the_way', 'arrived', 'delivered', 'rejected', 'cancelled']

export function Bookings() {
  const [status, setStatus] = useState<BookingStatus | 'all'>('all')
  const { data, error, loading, reload } = useAsync(() => listBookings({ status }), [status])

  const onChange = async (id: string, next: BookingStatus) => {
    try {
      await setBookingStatus(id, next)
      reload()
    } catch (e) {
      alert(e instanceof Error ? e.message : 'Update failed')
    }
  }

  return (
    <div>
      <div className="mb-6 flex items-center justify-between">
        <h2 className="text-2xl font-semibold text-slate-900">Bookings</h2>
        <div className="flex gap-2">
          <select value={status} onChange={(e) => setStatus(e.target.value as BookingStatus | 'all')} className="rounded-lg border px-3 py-2 text-sm">
            {statuses.map((s) => <option key={s} value={s}>{s.replace(/_/g, ' ')}</option>)}
          </select>
          <button
            disabled={!data?.length}
            onClick={() => data && downloadCsv('bookings.csv', toCsv(data as unknown as Record<string, unknown>[]))}
            className="rounded-lg bg-slate-900 px-3 py-2 text-sm text-white disabled:opacity-40"
          >
            Export CSV
          </button>
        </div>
      </div>
      {loading && <p className="text-slate-500">Loading…</p>}
      {error && <p className="text-rose-600">{error}</p>}
      {data && (
        <div className="overflow-x-auto rounded-xl bg-white ring-1 ring-slate-200">
          <table className="w-full text-left text-sm">
            <thead className="bg-slate-50 text-slate-600">
              <tr>
                <th className="px-4 py-3">Address</th>
                <th className="px-4 py-3">Litres</th>
                <th className="px-4 py-3">Amount</th>
                <th className="px-4 py-3">Scheduled</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3">Change to</th>
              </tr>
            </thead>
            <tbody>
              {data.map((b) => (
                <tr key={b.id} className="border-t">
                  <td className="px-4 py-3">{b.pickup_address}</td>
                  <td className="px-4 py-3">{b.litres}</td>
                  <td className="px-4 py-3">₹ {Number(b.amount).toFixed(2)}</td>
                  <td className="px-4 py-3">{new Date(b.scheduled_at).toLocaleString()}</td>
                  <td className="px-4 py-3"><StatusBadge value={b.status} /></td>
                  <td className="px-4 py-3">
                    <select value={b.status} onChange={(e) => onChange(b.id, e.target.value as BookingStatus)} className="rounded border px-2 py-1 text-xs">
                      {statuses.filter((s) => s !== 'all').map((s) => <option key={s} value={s}>{s.replace(/_/g, ' ')}</option>)}
                    </select>
                  </td>
                </tr>
              ))}
              {data.length === 0 && (
                <tr><td colSpan={6} className="px-4 py-6 text-center text-slate-500">No bookings.</td></tr>
              )}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}
