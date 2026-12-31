import { supabase } from '../lib/supabase'
import type { Tanker, TankerStatus } from '../types/database'

export async function listTankers() {
  const { data, error } = await supabase.from('tankers').select('*').order('name')
  if (error) throw error
  return data as Tanker[]
}

export async function updateTanker(id: string, patch: Partial<Pick<Tanker, 'price_per_litre' | 'status' | 'driver_id' | 'name'>>) {
  const { error } = await supabase.from('tankers').update(patch).eq('id', id)
  if (error) throw error
}

export async function createTanker(input: {
  name: string; registration_no: string; capacity_litres: number; price_per_litre: number; status?: TankerStatus
}) {
  const { error } = await supabase.from('tankers').insert({ status: 'offline', ...input })
  if (error) throw error
}
