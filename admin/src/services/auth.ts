import { isMock } from '../lib/config'
import { supabase } from '../lib/supabase'
import { mockProfiles } from '../mock/store'
import type { Profile } from '../types/database'

// Mock session: the demo admin is signed in after "Continue with Google".
const MOCK_KEY = 'waterzz-mock-session'
type Listener = () => void
const listeners = new Set<Listener>()

export function mockSession(): string | null {
  return localStorage.getItem(MOCK_KEY)
}

export function onMockChange(fn: Listener) {
  listeners.add(fn)
  return () => listeners.delete(fn)
}

export function signInWithGoogle() {
  if (isMock) {
    localStorage.setItem(MOCK_KEY, 'u-admin')
    listeners.forEach((f) => f())
    return Promise.resolve()
  }
  return supabase.auth.signInWithOAuth({ provider: 'google', options: { redirectTo: window.location.origin } })
}

export function signOut() {
  if (isMock) {
    localStorage.removeItem(MOCK_KEY)
    listeners.forEach((f) => f())
    return Promise.resolve()
  }
  return supabase.auth.signOut()
}

export async function getMyProfile(): Promise<Profile | null> {
  if (isMock) {
    const id = mockSession()
    return mockProfiles.find((p) => p.id === id) ?? null
  }
  const { data: session } = await supabase.auth.getSession()
  const uid = session.session?.user.id
  if (!uid) return null
  const { data, error } = await supabase.from('profiles').select('*').eq('id', uid).single()
  if (error) throw error
  return data
}
