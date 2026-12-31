// Mock mode runs the whole dashboard with in-memory data when no Supabase URL is set.
export const isMock = !import.meta.env.VITE_SUPABASE_URL
export const mapsKey = (import.meta.env.VITE_GOOGLE_MAPS_API_KEY as string | undefined) ?? ''
