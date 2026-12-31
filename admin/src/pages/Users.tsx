import { useAsync } from '../hooks/useAsync'
import { listUsers, setUserBlocked, setUserRole } from '../services/users'
import type { UserRole } from '../types/database'

const roles: UserRole[] = ['customer', 'driver', 'admin']

export function Users() {
  const { data, error, loading, reload } = useAsync(listUsers, [])

  const onRole = async (id: string, role: UserRole) => {
    if (!confirm(`Change this user's role to ${role}?`)) return
    await setUserRole(id, role)
    reload()
  }

  const onBlock = async (id: string, blocked: boolean) => {
    await setUserBlocked(id, blocked)
    reload()
  }

  return (
    <div>
      <h2 className="mb-6 text-2xl font-semibold text-slate-900">Users</h2>
      {loading && <p className="text-slate-500">Loading…</p>}
      {error && <p className="text-rose-600">{error}</p>}
      {data && (
        <div className="overflow-x-auto rounded-xl bg-white ring-1 ring-slate-200">
          <table className="w-full text-left text-sm">
            <thead className="bg-slate-50 text-slate-600">
              <tr>
                <th className="px-4 py-3">Name</th>
                <th className="px-4 py-3">Email</th>
                <th className="px-4 py-3">Role</th>
                <th className="px-4 py-3">Access</th>
                <th className="px-4 py-3">Joined</th>
              </tr>
            </thead>
            <tbody>
              {data.map((u) => (
                <tr key={u.id} className="border-t">
                  <td className="px-4 py-3">{u.full_name ?? '—'}</td>
                  <td className="px-4 py-3">{u.email}</td>
                  <td className="px-4 py-3">
                    <select value={u.role} onChange={(e) => onRole(u.id, e.target.value as UserRole)} className="rounded border px-2 py-1 text-xs">
                      {roles.map((r) => <option key={r} value={r}>{r}</option>)}
                    </select>
                  </td>
                  <td className="px-4 py-3">
                    <button onClick={() => onBlock(u.id, !u.is_blocked)} className={`rounded px-2 py-1 text-xs ${u.is_blocked ? 'bg-emerald-600 text-white' : 'bg-rose-600 text-white'}`}>
                      {u.is_blocked ? 'Unblock' : 'Block'}
                    </button>
                  </td>
                  <td className="px-4 py-3">{new Date(u.created_at).toLocaleDateString()}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  )
}
