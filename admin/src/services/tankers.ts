import { isMock } from '../lib/config'
import { supabase } from '../lib/supabase'
import { mockAddTanker, mockTankers, mockUpdateTanker } from '../mock/store'
import type { Tanker, TankerStatus } from '../types/database'

export async function listTankers(): Promise<Tanker[]> {
  if (isMock) return mockTankers.slice().sort((a, b) => a.name.localeCompare(b.name))
  const { data, error } = await supabase.from('tankers').select('*').order('name')
  if (error) throw error
  return data as Tanker[]
}

export async function updateTanker(id: string, patch: Partial<Pick<Tanker, 'price_per_litre' | 'status' | 'driver_id' | 'name'>>) {
  if (isMock) return mockUpdateTanker(id, patch)
  const { error } = await supabase.from('tankers').update(patch).eq('id', id)
  if (error) throw error
}

export async function createTanker(input: { name: string; registration_no: string; capacity_litres: number; price_per_litre: number; status?: TankerStatus }) {
  if (isMock) return mockAddTanker(input)
  const { error } = await supabase.from('tankers').insert({ status: 'offline', ...input })
  if (error) throw error
}
