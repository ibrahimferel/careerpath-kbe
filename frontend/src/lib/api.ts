import type { HasilAlasan, HasilAnalisis, Katalog, Profil, ProfilContoh } from './types'

const BASE = process.env.NEXT_PUBLIC_API_BASE ?? ''

export class ApiError extends Error {
  status: number
  kode: string
  constructor(status: number, kode: string, pesan: string) {
    super(pesan)
    this.name = 'ApiError'
    this.status = status
    this.kode = kode
  }
}

async function panggil<T>(path: string, body?: unknown, signal?: AbortSignal): Promise<T> {
  let res: Response
  try {
    res = await fetch(BASE + path, {
      method: body === undefined ? 'GET' : 'POST',
      headers: body === undefined ? undefined : { 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal,
    })
  } catch (e) {
    if (e instanceof DOMException && e.name === 'AbortError') throw e
    throw new ApiError(0, 'jaringan', 'Server Prolog tidak dapat dihubungi.')
  }
  let data: unknown = null
  try {
    data = await res.json()
  } catch {
    // Badan bukan JSON: ditangani di bawah lewat status.
  }
  if (!res.ok) {
    const err = (data as { error?: { kode?: string; pesan?: string } } | null)?.error
    throw new ApiError(
      res.status,
      err?.kode ?? 'tidak_dikenal',
      err?.pesan ?? `Server menjawab dengan status ${res.status}.`,
    )
  }
  return data as T
}

export const api = {
  katalog: (signal?: AbortSignal) => panggil<Katalog>('/api/katalog', undefined, signal),
  contoh: () => panggil<ProfilContoh>('/api/contoh'),
  analisis: (profil: Profil, target: string, targetBaru: string | null) =>
    panggil<HasilAnalisis>('/api/analisis', {
      ...profil,
      target,
      ...(targetBaru ? { target_baru: targetBaru } : {}),
    }),
  alasan: (profil: Profil, target: string, kode: string) =>
    panggil<HasilAlasan>('/api/alasan', { ...profil, target, kode }),
}
