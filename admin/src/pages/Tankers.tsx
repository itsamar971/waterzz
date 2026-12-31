import { useState, type FormEvent } from 'react'
import { StatusBadge } from '../components/StatusBadge'
import { useAsync } from '../hooks/useAsync'
import { createTanker, listTankers, updateTanker } from '../services/tankers'
import type { TankerStatus } from '../types/database'

export function Tankers() {
  const { data, error, loading, reload } = useAsync(listTankers, [])
  const [form, setForm] = useState({ name: '', registration_no: '', capacity_litres: 10000, price_per_litre: 1 })
  const [formError, setFormError] = useState<string | null>(null)

  const onCreate = async (e: FormEvent) => {
    e.preventDefault()
    setFormError(null)
    try {
      await createTanker(form)
      setForm({ name: '', registration_no: '', capacity_litres: 10000, price_per_litre: 1 })
      reload()
    } catch (err) {
      setFormError(err instanceof Error ? err.message : 'Could not add tanker')
    }
  }

  const onPrice = async (id: string, value: string) => {
    const price = Number(value)
    if (Number.isNaN(price) || price < 0) return alert('Enter a valid price')
    await updateTanker(id, { price_per_litre: price })
    reload()
  }

  const onStatus = async (id: string, status: TankerStatus) => {
    await updateTanker(id, { status })
    reload()
  }

  return (
    <div>
      <h2 className="mb-6 text-2xl font-semibold text-slate-900">Tankers</h2>

      <form onSubmit={onCreate} className="mb-6 grid grid-cols-2 gap-3 rounded-xl bg-white p-4 ring-1 ring-slate-200 lg:grid-cols-5">
        <input required placeholder="Name" value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} className="rounded border px-3 py-2 text-sm" />
        <input required placeholder="Registration no." value={form.registration_no} onChange={(e) => setForm({ ...form, registration_no: e.target.value })} className="rounded border px-3 py-2 text-sm" />
        <input required type="number" min={1} placeholder="Capacity (L)" value={form.capacity_litres} onChange={(e) => setForm({ ...form, capacity_litres: Number(e.target.value) })} className="rounded border px-3 py-2 text-sm" />
        <input required type="number" min={0} step="0.01" placeholder="Price per litre" value={form.price_per_litre} onChange={(e) => setForm({ ...form, price_per_litre: Number(e.target.value) })} className="rounded border px-3 py-2 text-sm" />
        <button className="rounded-lg bg-slate-900 px-3 py-2 text-sm text-white">Add tanker</button>
        {formError && <p className="col-span-full text-sm text-rose-600">{formError}</p>}
      </form>

      {loading && <p className="text-slate-500">Loading…</p>}
      {error && <p className="text-rose-600">{error}</p>}
      {data && (
        <div className="overflow-x-auto rounded-xl bg-white ring-1 ring-slate-200">
          <table className="w-full text-left text-sm">
            <thead className="bg-slate-50 text-slate-600">
              <tr>
                <th className="px-4 py-3">Name</th>
                <th className="px-4 py-3">Registration</th>
                <th className="px-4 py-3">Capacity (L)</th>
                <th className="px-4 py-3">Price / litre (₹)</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3">Set status</th>
              </tr>
            </thead>
            <tbody>
              {data.map((t) => (
                <tr key={t.id} className="border-t">
                  <td className="px-4 py-3">{t.name}</td>
                  <td className="px-4 py-3">{t.registration_no}</td>
                  <td className="px-4 py-3">{t.capacity_litres}</td>
                  <td className="px-4 py-3">
                    <input
                      type="number" step="0.01" defaultValue={t.price_per_litre}
                      onBlur={(e) => e.target.value !== String(t.price_per_litre) && onPrice(t.id, e.target.value)}
                      className="w-24 rounded border px-2 py-1 text-sm"
                    />
                  </td>
                  <td className="px-4 py-3"><StatusBadge value={t.status} /></td>
                  <td className="px-4 py-3">
                    <select value={t.status} onChange={(e) => onStatus(t.id, e.target.value as TankerStatus)} className="rounded border px-2 py-1 text-xs">
                      <option value="available">available</option>
                      <option value="busy">busy</option>
                      <option value="offline">offline</option>
                    </select>
                  </td>
                </tr>
              ))}
              {data.length === 0 && <tr><td colSpan={6} className="px-4 py-6 text-center text-slate-500">No tankers yet.</td></tr>}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}
