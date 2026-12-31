import { supabase } from '../lib/supabase'

export function signInWithGoogle() {
  return supabase.auth.signInWithOAuth({
    provider: 'google',
    options: { redirectTo: window.location.origin },
  })
}

export function signOut() {
  return supabase.auth.signOut()
}

export async function getMyProfile() {
  const { data: session } = await supabase.auth.getSession()
  const uid = session.session?.user.id
  if (!uid) return null
  const { data, error } = await supabase.from('profiles').select('*').eq('id', uid).single()
  if (error) throw error
  return data
}
