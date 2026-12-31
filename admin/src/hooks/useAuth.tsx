import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import type { Session } from '@supabase/supabase-js'
import { isMock } from '../lib/config'
import { supabase } from '../lib/supabase'
import { getMyProfile, mockSession, onMockChange } from '../services/auth'
import type { Profile } from '../types/database'

interface AuthState {
  session: Session | null
  profile: Profile | null
  loading: boolean
}

const AuthContext = createContext<AuthState>({ session: null, profile: null, loading: true })

export function AuthProvider({ children }: { children: ReactNode }) {
  const [session, setSession] = useState<Session | null>(null)
  const [profile, setProfile] = useState<Profile | null>(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    if (isMock) {
      const refresh = async () => {
        const id = mockSession()
        setSession(id ? ({ user: { id } } as unknown as Session) : null)
        setProfile(await getMyProfile())
        setLoading(false)
      }
      refresh()
      return onMockChange(refresh)
    }

    const load = async (s: Session | null) => {
      setSession(s)
      if (s) {
        try {
          setProfile(await getMyProfile())
        } catch {
          setProfile(null)
        }
      } else {
        setProfile(null)
      }
      setLoading(false)
    }
    supabase.auth.getSession().then(({ data }) => load(data.session))
    const { data: sub } = supabase.auth.onAuthStateChange((_e, s) => load(s))
    return () => sub.subscription.unsubscribe()
  }, [])

  return <AuthContext.Provider value={{ session, profile, loading }}>{children}</AuthContext.Provider>
}

export function useAuth() {
  return useContext(AuthContext)
}
