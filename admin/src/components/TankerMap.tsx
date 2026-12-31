import { mapsKey } from '../lib/config'
import type { Tanker } from '../types/database'

// Shows tanker positions. Always draws an offline plot; when a Maps key is set,
// also shows the selected tanker on a Google map.
export function TankerMap({ tankers, selectedId, onSelect }: { tankers: Tanker[]; selectedId: string | null; onSelect: (id: string) => void }) {
  const located = tankers.filter((t) => t.current_lat != null && t.current_lng != null)
  const lats = located.map((t) => t.current_lat as number)
  const lngs = located.map((t) => t.current_lng as number)
  const minLat = Math.min(...lats, 0), maxLat = Math.max(...lats, 1)
  const minLng = Math.min(...lngs, 0), maxLng = Math.max(...lngs, 1)
  const x = (lng: number) => 20 + ((lng - minLng) / Math.max(maxLng - minLng, 0.0001)) * 460
  const y = (lat: number) => 20 + (1 - (lat - minLat) / Math.max(maxLat - minLat, 0.0001)) * 260
  const selected = located.find((t) => t.id === selectedId) ?? located[0]

  return (
    <div className="grid gap-4 lg:grid-cols-2">
      <div className="rounded-xl bg-white p-4 ring-1 ring-slate-200">
        <svg viewBox="0 0 500 300" className="h-72 w-full rounded bg-slate-100" role="img" aria-label="Tanker positions">
          {located.map((t) => (
            <g key={t.id} onClick={() => onSelect(t.id)} className="cursor-pointer">
              <circle cx={x(t.current_lng as number)} cy={y(t.current_lat as number)} r={selected?.id === t.id ? 10 : 7}
                fill={t.status === 'busy' ? '#d97706' : '#059669'} />
              <text x={x(t.current_lng as number) + 12} y={y(t.current_lat as number) + 4} fontSize="12" fill="#334155">{t.name}</text>
            </g>
          ))}
        </svg>
        <p className="mt-2 text-xs text-slate-500">Green: available · Amber: busy. Click a marker to select.</p>
      </div>
      <div className="rounded-xl bg-white p-4 ring-1 ring-slate-200">
        {selected && mapsKey ? (
          <iframe title="Google map" className="h-72 w-full rounded" loading="lazy"
            src={`https://www.google.com/maps/embed/v1/view?key=${mapsKey}&center=${selected.current_lat},${selected.current_lng}&zoom=14`} />
        ) : (
          <div className="flex h-72 items-center justify-center rounded bg-slate-50 text-sm text-slate-500">
            {selected ? `${selected.name}: ${selected.current_lat?.toFixed(4)}, ${selected.current_lng?.toFixed(4)}` : 'No tanker has a location yet.'}
            {!mapsKey && <span className="block">Add VITE_GOOGLE_MAPS_API_KEY to show the Google map.</span>}
          </div>
        )}
      </div>
    </div>
  )
}
