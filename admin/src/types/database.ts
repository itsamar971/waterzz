export type UserRole = 'customer' | 'driver' | 'admin'
export type TankerStatus = 'available' | 'busy' | 'offline'
export type BookingStatus =
  | 'pending' | 'accepted' | 'rejected' | 'on_the_way' | 'arrived' | 'delivered' | 'cancelled'

export interface Profile {
  id: string
  full_name: string | null
  email: string | null
  phone: string | null
  avatar_url: string | null
  role: UserRole
  is_blocked: boolean
  created_at: string
}

export interface Tanker {
  id: string
  driver_id: string | null
  registration_no: string
  name: string
  capacity_litres: number
  price_per_litre: number
  status: TankerStatus
  current_lat: number | null
  current_lng: number | null
  location_updated_at: string | null
  created_at: string
}

export interface Booking {
  id: string
  customer_id: string
  tanker_id: string
  pickup_address: string
  pickup_lat: number | null
  pickup_lng: number | null
  litres: number
  amount: number
  scheduled_at: string
  status: BookingStatus
  cancel_reason: string | null
  created_at: string
  updated_at: string
}
