import { supabase } from '../lib/supabase'
import type { Booking, BookingStatus } from '../types/database'

export async function listBookings(filter: { status?: BookingStatus | 'all'; from?: string; to?: string } = {}) {
  let q = supabase.from('bookings').select('*').order('created_at', { ascending: false })
  if (filter.status && filter.status !== 'all') q = q.eq('status', filter.status)
  if (filter.from) q = q.gte('scheduled_at', filter.from)
  if (filter.to) q = q.lte('scheduled_at', filter.to)
  const { data, error } = await q
  if (error) throw error
  return data as Booking[]
}

export async function setBookingStatus(id: string, status: BookingStatus) {
  const { error } = await supabase.from('bookings').update({ status }).eq('id', id)
  if (error) throw error
}
