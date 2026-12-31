import { signInWithGoogle } from '../services/auth'

export function Login() {
  return (
    <div className="flex min-h-screen items-center justify-center bg-slate-100">
      <div className="w-full max-w-sm rounded-2xl bg-white p-8 text-center shadow-sm ring-1 ring-slate-200">
        <h1 className="text-xl font-bold text-slate-900">Waterzz Admin</h1>
        <p className="mt-2 text-sm text-slate-500">Sign in with your admin Google account.</p>
        <button
          onClick={() => signInWithGoogle()}
          className="mt-6 w-full rounded-lg bg-slate-900 px-4 py-2.5 text-sm font-medium text-white hover:bg-slate-700"
        >
          Continue with Google
        </button>
      </div>
    </div>
  )
}
