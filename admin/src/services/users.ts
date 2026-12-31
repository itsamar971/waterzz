import { supabase } from '../lib/supabase'
import type { Profile, UserRole } from '../types/database'

export async function listUsers() {
  const { data, error } = await supabase.from('profiles').select('*').order('created_at', { ascending: false })
  if (error) throw error
  return data as Profile[]
}

export async function setUserRole(id: string, role: UserRole) {
  const { error } = await supabase.from('profiles').update({ role }).eq('id', id)
  if (error) throw error
}

export async function setUserBlocked(id: string, is_blocked: boolean) {
  const { error } = await supabase.from('profiles').update({ is_blocked }).eq('id', id)
  if (error) throw error
}
