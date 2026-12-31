import { BrowserRouter, Navigate, Route, Routes } from 'react-router-dom'
import { AuthProvider, useAuth } from './hooks/useAuth'
import { Layout } from './components/Layout'
import { Login } from './pages/Login'
import { Denied } from './pages/Denied'
import { Overview } from './pages/Overview'
import { Bookings } from './pages/Bookings'
import { Tankers } from './pages/Tankers'
import { Users } from './pages/Users'
import { Reports } from './pages/Reports'
import { LiveMap } from './pages/LiveMap'

function Gate() {
  const { session, profile, loading } = useAuth()
  if (loading) return <div className="p-8 text-slate-500">Loading…</div>
  if (!session) return <Login />
  if (!profile || profile.role !== 'admin' || profile.is_blocked) return <Denied />
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<Overview />} />
        <Route path="bookings" element={<Bookings />} />
        <Route path="tankers" element={<Tankers />} />
        <Route path="users" element={<Users />} />
        <Route path="map" element={<LiveMap />} />
        <Route path="reports" element={<Reports />} />
        <Route path="*" element={<Navigate to="/" replace />} />
      </Route>
    </Routes>
  )
}

export default function App() {
  return (
    <AuthProvider>
      <BrowserRouter>
        <Gate />
      </BrowserRouter>
    </AuthProvider>
  )
}
