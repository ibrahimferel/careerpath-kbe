// Bentuk JSON dari backend Prolog (lihat docs/API.md di akar repo).

export type Premis =
  | { jenis: 'fakta' | 'tidak_ada' | 'hasil'; isi: string }
  | { jenis: 'sub'; jejak: Jejak }

export interface Jejak {
  aturan: string
  kesimpulan: string
  premis: Premis[]
}

export interface MataKuliah {
  kode: string
  nama: string
  sks: number
  semester: number
  jenis: string
}

export interface Skill {
  id: string
  nama: string
  sumber: string
}

export interface Peran {
  id: string
  nama: string
}

export interface Katalog {
  mode: 'contoh' | 'final'
  sementara: boolean
  mata_kuliah: MataKuliah[]
  skill: Skill[]
  peran: Peran[]
  nilai: string[]
  kebutuhan: { peran: string; skill: string; level_minimum: number; kategori: string }[]
  pemetaan: { kode: string; skill: string; level_ajar: number }[]
  status_kb: { jumlah_skill: number; skill_tanpa_pemetaan: number; catatan: string }
}

export interface BarisTranskrip {
  kode: string
  nilai: string
}

export interface ProfilContoh {
  id: string
  nama: string
  semester: number
  ips: number
  transkrip: BarisTranskrip[]
}

export type StatusSkill = 'dikuasai' | 'kurang' | 'belum_lulus' | 'tidak_diketahui'
export type StatusGap = 'terpenuhi' | 'kurang' | 'belum_lulus' | 'tidak_diketahui'
export type Kesiapan = 'siap' | 'hampir' | 'belum'

export interface HasilSkill {
  id: string
  nama: string
  status: StatusSkill
  level: number | null
  kode_mk: string | null
  penjelasan: string
  jejak: Jejak
}

export interface HasilGap {
  id: string
  nama: string
  status: StatusGap
  level: number | null
  level_minimum: number
  kode_mk: string | null
  jejak: Jejak
}

export type Alasan =
  | { kode: 'sudah_lulus' }
  | { kode: 'tidak_menutup_gap_wajib' }
  | { kode: 'prasyarat_belum_lulus'; mata_kuliah: string[] }
  | { kode: 'melebihi_batas_sks'; total_sks: number; batas_sks: number }

export interface KeputusanMK {
  kode: string
  nama: string
  status: 'direkomendasikan' | 'ditolak' | 'tidak_direkomendasikan'
  alasan: Alasan[]
  penjelasan: string
  jejak: Jejak
  sks?: number
  skill_ditutup?: string[]
}

export interface RingkasanPeran {
  id: string
  nama: string
  status: Kesiapan
  jumlah_belum_terpenuhi: number
  jumlah_tidak_diketahui: number
  preferensi_terpenuhi: number
  preferensi_total: number
}

export interface HasilAnalisis {
  mode: 'contoh' | 'final'
  sementara: boolean
  target: string
  skill: HasilSkill[]
  gap: HasilGap[]
  kesiapan: {
    status: Kesiapan
    jumlah_belum_terpenuhi: number
    penjelasan: string
    jejak: Jejak
  }
  rekomendasi: {
    batas_sks: number
    direkomendasikan: KeputusanMK[]
    ditolak: KeputusanMK[]
  }
  perbandingan: { peringkat: RingkasanPeran[]; paling_cocok: RingkasanPeran | null }
  what_if: {
    asal: RingkasanPeran
    baru: RingkasanPeran
    selisih: number
    hanya_baru: string[]
    hanya_asal: string[]
  } | null
}

export interface HasilAlasan extends KeputusanMK {
  mode: 'contoh' | 'final'
  sementara: boolean
  target: string
}

/** Profil yang dikirim ke POST /api/analisis dan /api/alasan. */
export interface Profil {
  semester: number
  ips: number
  transkrip: BarisTranskrip[]
}
