import { NavLink, Outlet } from 'react-router-dom'
import { signOut } from '../services/auth'
import { useAuth } from '../hooks/useAuth'

const links = [
  { to: '/', label: 'Overview' },
  { to: '/bookings', label: 'Bookings' },
  { to: '/tankers', label: 'Tankers' },
  { to: '/users', label: 'Users' },
  { to: '/map', label: 'Live map' },
  { to: '/reports', label: 'Reports' },
]

export function Layout() {
  const { profile } = useAuth()
  return (
    <div className="flex min-h-screen bg-slate-50">
      <aside className="w-56 bg-slate-900 p-4 text-slate-100">
        <h1 className="mb-6 text-lg font-bold">Waterzz Admin</h1>
        <nav className="flex flex-col gap-1">
          {links.map((l) => (
            <NavLink
              key={l.to}
              to={l.to}
              end={l.to === '/'}
              className={({ isActive }) =>
                `rounded-lg px-3 py-2 text-sm ${isActive ? 'bg-slate-700 text-white' : 'text-slate-300 hover:bg-slate-800'}`
              }
            >
              {l.label}
            </NavLink>
          ))}
        </nav>
        <div className="mt-8 text-xs text-slate-400">
          <p className="truncate">{profile?.email}</p>
          <button onClick={() => signOut()} className="mt-2 text-slate-300 underline">
            Sign out
          </button>
        </div>
      </aside>
      <main className="flex-1 p-8">
        <Outlet />
      </main>
    </div>
  )
}
