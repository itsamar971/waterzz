import { isMock } from '../lib/config'
import { supabase } from '../lib/supabase'
import { mockBookings, mockTankers } from '../mock/store'
import type { Booking } from '../types/database'

export interface Summary {
  total: number
  pending: number
  delivered: number
  cancelled: number
  revenue: number
  busyTankers: number
}

export async function getSummary(): Promise<Summary> {
  let rows: Pick<Booking, 'status' | 'amount'>[]
  let busy: number
  if (isMock) {
    rows = mockBookings
    busy = mockTankers.filter((t) => t.status === 'busy').length
  } else {
    const [bookingsRes, tankersRes] = await Promise.all([
      supabase.from('bookings').select('status, amount'),
      supabase.from('tankers').select('status').eq('status', 'busy'),
    ])
    if (bookingsRes.error) throw bookingsRes.error
    if (tankersRes.error) throw tankersRes.error
    rows = bookingsRes.data as Pick<Booking, 'status' | 'amount'>[]
    busy = tankersRes.data.length
  }
  return {
    total: rows.length,
    pending: rows.filter((b) => b.status === 'pending').length,
    delivered: rows.filter((b) => b.status === 'delivered').length,
    cancelled: rows.filter((b) => b.status === 'cancelled').length,
    revenue: rows.filter((b) => b.status === 'delivered').reduce((s, b) => s + Number(b.amount), 0),
    busyTankers: busy,
  }
}

export function toCsv(rows: Record<string, unknown>[]): string {
  if (rows.length === 0) return ''
  const headers = Object.keys(rows[0])
  const escape = (v: unknown) => `"${String(v ?? '').replace(/"/g, '""')}"`
  return [headers.join(','), ...rows.map((r) => headers.map((h) => escape(r[h])).join(','))].join('\n')
}

export function downloadCsv(filename: string, csv: string) {
  const blob = new Blob([csv], { type: 'text/csv;charset=utf-8' })
  const link = document.createElement('a')
  link.href = URL.createObjectURL(blob)
  link.download = filename
  link.click()
  URL.revokeObjectURL(link.href)
}
