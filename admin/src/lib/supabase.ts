import { createClient } from '@supabase/supabase-js'
import { isMock } from './config'

const url = import.meta.env.VITE_SUPABASE_URL as string
const anonKey = import.meta.env.VITE_SUPABASE_ANON_KEY as string

// Null in mock mode; services check isMock before using it.
export const supabase = isMock ? (null as never) : createClient(url, anonKey)
