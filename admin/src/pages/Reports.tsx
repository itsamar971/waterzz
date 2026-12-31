import { useState } from 'react'
import { listBookings } from '../services/bookings'
import { downloadCsv, toCsv } from '../services/reports'

export function Reports() {
  const today = new Date().toISOString().slice(0, 10)
  const [from, setFrom] = useState(today)
  const [to, setTo] = useState(today)
  const [busy, setBusy] = useState(false)

  const exportRange = async () => {
    setBusy(true)
    try {
      const rows = await listBookings({
        status: 'delivered',
        from: new Date(from).toISOString(),
        to: new Date(new Date(to).getTime() + 86_400_000).toISOString(),
      })
      downloadCsv(`delivered_${from}_to_${to}.csv`, toCsv(rows as unknown as Record<string, unknown>[]))
    } catch (e) {
      alert(e instanceof Error ? e.message : 'Export failed')
    } finally {
      setBusy(false)
    }
  }

  return (
    <div>
      <h2 className="mb-6 text-2xl font-semibold text-slate-900">Reports</h2>
      <div className="flex flex-wrap items-end gap-3 rounded-xl bg-white p-5 ring-1 ring-slate-200">
        <label className="text-sm">From<input type="date" value={from} onChange={(e) => setFrom(e.target.value)} className="ml-2 rounded border px-2 py-1" /></label>
        <label className="text-sm">To<input type="date" value={to} onChange={(e) => setTo(e.target.value)} className="ml-2 rounded border px-2 py-1" /></label>
        <button disabled={busy} onClick={exportRange} className="rounded-lg bg-slate-900 px-4 py-2 text-sm text-white disabled:opacity-50">
          {busy ? 'Exporting…' : 'Export delivered bookings (CSV)'}
        </button>
      </div>
    </div>
  )
}
