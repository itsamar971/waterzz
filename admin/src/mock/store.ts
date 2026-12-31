import type { Booking, BookingStatus, Profile, Tanker, TankerStatus, UserRole } from '../types/database'

// In-memory demo data. Lost on page reload, which is fine for demos and tests.
const now = Date.now()
const hour = 3_600_000

export const mockProfiles: Profile[] = [
  { id: 'u-admin', full_name: 'Demo Admin', email: 'admin@waterzz.test', phone: null, avatar_url: null, role: 'admin', is_blocked: false, created_at: new Date(now - 30 * 864e5).toISOString() },
  { id: 'u-driver1', full_name: 'Ravi Driver', email: 'ravi@waterzz.test', phone: null, avatar_url: null, role: 'driver', is_blocked: false, created_at: new Date(now - 20 * 864e5).toISOString() },
  { id: 'u-driver2', full_name: 'Suresh Driver', email: 'suresh@waterzz.test', phone: null, avatar_url: null, role: 'driver', is_blocked: false, created_at: new Date(now - 15 * 864e5).toISOString() },
  { id: 'u-cust1', full_name: 'Anita Customer', email: 'anita@waterzz.test', phone: null, avatar_url: null, role: 'customer', is_blocked: false, created_at: new Date(now - 10 * 864e5).toISOString() },
  { id: 'u-cust2', full_name: 'Blocked User', email: 'blocked@waterzz.test', phone: null, avatar_url: null, role: 'customer', is_blocked: true, created_at: new Date(now - 5 * 864e5).toISOString() },
]

export const mockTankers: Tanker[] = [
  { id: 't-1', driver_id: 'u-driver1', registration_no: 'KA-01-AB-1234', name: 'Tanker Alpha', capacity_litres: 10000, price_per_litre: 2.5, status: 'available', current_lat: 12.9716, current_lng: 77.5946, location_updated_at: new Date(now).toISOString(), created_at: new Date(now - 40 * 864e5).toISOString() },
  { id: 't-2', driver_id: 'u-driver2', registration_no: 'KA-02-CD-5678', name: 'Tanker Beta', capacity_litres: 5000, price_per_litre: 3, status: 'busy', current_lat: 12.9352, current_lng: 77.6245, location_updated_at: new Date(now).toISOString(), created_at: new Date(now - 40 * 864e5).toISOString() },
  { id: 't-3', driver_id: null, registration_no: 'KA-03-EF-9012', name: 'Tanker Gamma', capacity_litres: 15000, price_per_litre: 2.2, status: 'offline', current_lat: null, current_lng: null, location_updated_at: null, created_at: new Date(now - 40 * 864e5).toISOString() },
]

export const mockBookings: Booking[] = [
  { id: 'b-1', customer_id: 'u-cust1', tanker_id: 't-1', pickup_address: 'MG Road, Bengaluru', pickup_lat: 12.9756, pickup_lng: 77.6067, litres: 5000, amount: 12500, scheduled_at: new Date(now + 2 * hour).toISOString(), status: 'pending', cancel_reason: null, created_at: new Date(now - hour).toISOString(), updated_at: new Date(now - hour).toISOString() },
  { id: 'b-2', customer_id: 'u-cust1', tanker_id: 't-2', pickup_address: 'Koramangala 5th Block', pickup_lat: 12.9352, pickup_lng: 77.6245, litres: 2000, amount: 6000, scheduled_at: new Date(now + hour).toISOString(), status: 'on_the_way', cancel_reason: null, created_at: new Date(now - 2 * hour).toISOString(), updated_at: new Date(now - hour).toISOString() },
  { id: 'b-3', customer_id: 'u-cust1', tanker_id: 't-1', pickup_address: 'Indiranagar 100 Ft Road', pickup_lat: 12.9784, pickup_lng: 77.6408, litres: 3000, amount: 7500, scheduled_at: new Date(now - hour).toISOString(), status: 'delivered', cancel_reason: null, created_at: new Date(now - 5 * hour).toISOString(), updated_at: new Date(now - hour).toISOString() },
  { id: 'b-4', customer_id: 'u-cust1', tanker_id: 't-2', pickup_address: 'Jayanagar 4th Block', pickup_lat: 12.925, pickup_lng: 77.5938, litres: 4000, amount: 12000, scheduled_at: new Date(now - 2 * hour).toISOString(), status: 'delivered', cancel_reason: null, created_at: new Date(now - 6 * hour).toISOString(), updated_at: new Date(now - 2 * hour).toISOString() },
  { id: 'b-5', customer_id: 'u-cust1', tanker_id: 't-1', pickup_address: 'Whitefield Main Road', pickup_lat: 12.9698, pickup_lng: 77.75, litres: 1000, amount: 2500, scheduled_at: new Date(now + 3 * hour).toISOString(), status: 'cancelled', cancel_reason: 'Changed plans', created_at: new Date(now - 3 * hour).toISOString(), updated_at: new Date(now - 2 * hour).toISOString() },
  { id: 'b-6', customer_id: 'u-cust1', tanker_id: 't-1', pickup_address: 'HSR Layout Sector 2', pickup_lat: 12.9116, pickup_lng: 77.6389, litres: 6000, amount: 15000, scheduled_at: new Date(now + 5 * hour).toISOString(), status: 'accepted', cancel_reason: null, created_at: new Date(now - 30 * 60_000).toISOString(), updated_at: new Date(now - 30 * 60_000).toISOString() },
]

const allowed: Record<string, BookingStatus[]> = {
  pending: ['accepted', 'rejected', 'cancelled'],
  accepted: ['on_the_way', 'cancelled'],
  on_the_way: ['arrived'],
  arrived: ['delivered'],
}

export function mockSetBookingStatus(id: string, status: BookingStatus) {
  const b = mockBookings.find((x) => x.id === id)
  if (!b) throw new Error('Booking not found')
  if (b.status !== status && !(allowed[b.status] ?? []).includes(status)) {
    throw new Error(`Invalid status change from ${b.status} to ${status}`)
  }
  b.status = status
  b.updated_at = new Date().toISOString()
}

export function mockUpdateTanker(id: string, patch: Partial<Pick<Tanker, 'price_per_litre' | 'status' | 'driver_id' | 'name'>>) {
  const t = mockTankers.find((x) => x.id === id)
  if (!t) throw new Error('Tanker not found')
  Object.assign(t, patch)
}

export function mockAddTanker(input: { name: string; registration_no: string; capacity_litres: number; price_per_litre: number; status?: TankerStatus }) {
  if (mockTankers.some((t) => t.registration_no === input.registration_no)) throw new Error('Registration number already exists')
  mockTankers.push({ id: `t-${Date.now()}`, driver_id: null, current_lat: null, current_lng: null, location_updated_at: null, created_at: new Date().toISOString(), status: 'offline', ...input })
}

export function mockSetRole(id: string, role: UserRole) {
  const p = mockProfiles.find((x) => x.id === id)
  if (p) p.role = role
}

export function mockSetBlocked(id: string, blocked: boolean) {
  const p = mockProfiles.find((x) => x.id === id)
  if (p) p.is_blocked = blocked
}
