import { isMock } from '../lib/config'
import { supabase } from '../lib/supabase'
import { mockProfiles, mockSetBlocked, mockSetRole } from '../mock/store'
import type { Profile, UserRole } from '../types/database'

export async function listUsers(): Promise<Profile[]> {
  if (isMock) return mockProfiles.slice()
  const { data, error } = await supabase.from('profiles').select('*').order('created_at', { ascending: false })
  if (error) throw error
  return data as Profile[]
}

export async function setUserRole(id: string, role: UserRole) {
  if (isMock) return mockSetRole(id, role)
  const { error } = await supabase.from('profiles').update({ role }).eq('id', id)
  if (error) throw error
}

export async function setUserBlocked(id: string, is_blocked: boolean) {
  if (isMock) return mockSetBlocked(id, is_blocked)
  const { error } = await supabase.from('profiles').update({ is_blocked }).eq('id', id)
  if (error) throw error
}
