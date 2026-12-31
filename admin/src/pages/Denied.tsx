import { signOut } from '../services/auth'

export function Denied() {
  return (
    <div className="flex min-h-screen items-center justify-center bg-slate-100">
      <div className="max-w-sm rounded-2xl bg-white p-8 text-center shadow-sm ring-1 ring-slate-200">
        <h1 className="text-lg font-semibold text-slate-900">Access denied</h1>
        <p className="mt-2 text-sm text-slate-500">This account is not an admin. Ask an existing admin to grant access.</p>
        <button onClick={() => signOut()} className="mt-6 text-sm text-slate-700 underline">Sign out</button>
      </div>
    </div>
  )
}
