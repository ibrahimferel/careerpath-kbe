import type { Alasan, BarisTranskrip, Katalog, Kesiapan, StatusGap, StatusSkill } from './types'

export const kodeTampil = (kode: string) => kode.toUpperCase()
export const nilaiTampil = (nilai: string) => nilai.toUpperCase()

export const labelKesiapan: Record<Kesiapan, string> = {
  siap: 'Siap',
  hampir: 'Hampir siap',
  belum: 'Belum siap',
}

export const labelStatus: Record<StatusSkill | StatusGap, string> = {
  dikuasai: 'Dikuasai',
  terpenuhi: 'Terpenuhi',
  kurang: 'Level kurang',
  belum_lulus: 'Belum lulus',
  tidak_diketahui: 'Data belum tersedia',
}

export function indeksKatalog(k: Katalog) {
  return {
    mk: new Map(k.mata_kuliah.map((m) => [m.kode, m])),
    skill: new Map(k.skill.map((s) => [s.id, s])),
    peran: new Map(k.peran.map((p) => [p.id, p])),
  }
}
export type IndeksKatalog = ReturnType<typeof indeksKatalog>

/** EF4201 -> ef234201, sama dengan normalisasi di backend. Mengembalikan null bila tidak dikenal. */
export function normalisasiKode(input: string, mk: Map<string, unknown>): string | null {
  const t = input.trim().toLowerCase()
  if (mk.has(t)) return t
  const m = /^([a-z]{2})(\d{4})$/.exec(t)
  if (m) {
    const k = `${m[1]}23${m[2]}`
    if (mk.has(k)) return k
  }
  return null
}

/** Satu mata kuliah dan nilai per baris, misalnya "EF234104 AB". */
export function bacaTeksTranskrip(teks: string, idx: IndeksKatalog, nilaiValid: string[]) {
  const baris: BarisTranskrip[] = []
  const galat: string[] = []
  const dipakai = new Set<string>()
  teks.split(/\r?\n/).forEach((mentah, i) => {
    const line = mentah.trim()
    if (!line) return
    const bagian = line.split(/[\s,;\t]+/).filter(Boolean)
    if (bagian.length !== 2) {
      galat.push(`Baris ${i + 1}: tulis kode lalu nilai, misalnya EF234104 AB.`)
      return
    }
    const kode = normalisasiKode(bagian[0], idx.mk)
    const nilai = bagian[1].toLowerCase()
    if (!kode) galat.push(`Baris ${i + 1}: kode ${bagian[0].toUpperCase()} tidak ada di kurikulum.`)
    else if (!nilaiValid.includes(nilai))
      galat.push(`Baris ${i + 1}: nilai ${bagian[1].toUpperCase()} tidak dikenal.`)
    else if (dipakai.has(kode)) galat.push(`Baris ${i + 1}: ${kode.toUpperCase()} muncul dua kali.`)
    else {
      dipakai.add(kode)
      baris.push({ kode, nilai })
    }
  })
  return { baris, galat }
}

export function teksAlasan(a: Alasan, idx: IndeksKatalog): string {
  switch (a.kode) {
    case 'sudah_lulus':
      return 'Sudah lulus, jadi tidak perlu diulang.'
    case 'tidak_menutup_gap_wajib':
      return 'Tidak menutup skill wajib yang belum terpenuhi.'
    case 'prasyarat_belum_lulus':
      return `Prasyarat belum lulus: ${a.mata_kuliah
        .map((k) => `${idx.mk.get(k)?.nama ?? kodeTampil(k)} (${kodeTampil(k)})`)
        .join(', ')}.`
    case 'melebihi_batas_sks':
      return `Melebihi batas SKS: ${a.total_sks} dari maksimal ${a.batas_sks}.`
  }
}
