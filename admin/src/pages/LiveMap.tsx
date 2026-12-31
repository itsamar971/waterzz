import { useState } from 'react'
import { TankerMap } from '../components/TankerMap'
import { useAsync } from '../hooks/useAsync'
import { listTankers } from '../services/tankers'

export function LiveMap() {
  const { data, error, loading } = useAsync(listTankers, [])
  const [selected, setSelected] = useState<string | null>(null)
  return (
    <div>
      <h2 className="mb-6 text-2xl font-semibold text-slate-900">Live map</h2>
      {loading && <p className="text-slate-500">Loading…</p>}
      {error && <p className="text-rose-600">{error}</p>}
      {data && <TankerMap tankers={data} selectedId={selected} onSelect={setSelected} />}
    </div>
  )
}
