import { useEffect, useState } from 'react'
import { Loader2, Search } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Label } from '@/components/ui/label'
import { CourseCombobox } from '@/components/kit/course-combobox'
import { ToneBadge, type Tone } from '@/components/kit/status'
import { TombolJejak } from '@/components/kit/trace'
import { api, ApiError } from '@/lib/api'
import { kodeTampil, teksAlasan, type IndeksKatalog } from '@/lib/format'
import type { HasilAlasan, Katalog, Profil } from '@/lib/types'

const toneKeputusan: Record<HasilAlasan['status'], { tone: Tone; label: string }> = {
  direkomendasikan: { tone: 'ok', label: 'Dianjurkan' },
  ditolak: { tone: 'bad', label: 'Tidak dianjurkan' },
  tidak_direkomendasikan: { tone: 'warn', label: 'Tidak dianjurkan' },
}

export function CourseCheck({
  katalog,
  idx,
  profil,
  target,
  namaPeran,
  kodeAwal,
}: {
  katalog: Katalog
  idx: IndeksKatalog
  profil: Profil
  target: string
  namaPeran: string
  kodeAwal: string
}) {
  const [kode, setKode] = useState(kodeAwal)
  const [hasil, setHasil] = useState<HasilAlasan | null>(null)
  const [sibuk, setSibuk] = useState(false)
  const [galat, setGalat] = useState<string | null>(null)

  const periksa = async (k: string) => {
    if (!k) {
      setGalat('Pilih mata kuliah yang ingin diperiksa.')
      return
    }
    setSibuk(true)
    setGalat(null)
    try {
      setHasil(await api.alasan(profil, target, k))
    } catch (e) {
      setHasil(null)
      setGalat(e instanceof ApiError ? e.message : 'Pemeriksaan gagal dijalankan.')
    } finally {
      setSibuk(false)
    }
  }

  // Tombol "Periksa" di daftar rekomendasi mengisi kode lalu langsung memeriksa.
  useEffect(() => {
    if (kodeAwal) {
      setKode(kodeAwal)
      void periksa(kodeAwal)
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [kodeAwal])

  const t = hasil ? toneKeputusan[hasil.status] : null

  return (
    <div className="grid gap-8 lg:grid-cols-12">
      <div className="lg:col-span-5">
        <h3 className="text-xl">Periksa satu mata kuliah</h3>
        <p className="mt-2 mb-5 max-w-[62ch] text-base text-muted-foreground">
          Pilih mata kuliah apa saja untuk melihat keputusan dan alasannya bagi target {namaPeran},
          berdasarkan profil dari analisis terakhir.
        </p>
        <div className="grid gap-2">
          <Label htmlFor="cek-mk" className="text-sm font-medium">
            Mata kuliah
          </Label>
          <CourseCombobox
            id="cek-mk"
            value={kode}
            onChange={setKode}
            mataKuliah={katalog.mata_kuliah}
            invalid={!!galat && !kode}
            describedBy={galat ? 'err-cek' : undefined}
          />
          {galat && (
            <p id="err-cek" className="text-sm font-medium text-destructive">
              {galat}
            </p>
          )}
        </div>
        <Button className="mt-4 w-full sm:w-fit" onClick={() => periksa(kode)} disabled={sibuk}>
          {sibuk ? <Loader2 className="animate-spin" aria-hidden="true" /> : <Search aria-hidden="true" />}
          Periksa mata kuliah
        </Button>
      </div>

      <div className="lg:col-span-7" aria-live="polite">
        {hasil && t ? (
          <div className="rounded-3xl bg-cream p-7">
            <ToneBadge tone={t.tone}>{t.label}</ToneBadge>
            <h4 className="mt-3 text-xl leading-snug font-bold">{hasil.nama}</h4>
            <p className="text-sm text-muted-foreground tnum">
              {kodeTampil(hasil.kode)}
              {idx.mk.get(hasil.kode) && ` · ${idx.mk.get(hasil.kode)!.sks} SKS`}
            </p>
            <p className="mt-4 text-base leading-relaxed">{hasil.penjelasan}</p>
            {hasil.alasan.length > 0 && (
              <ul className="mt-4 grid gap-1.5">
                {hasil.alasan.map((a, i) => (
                  <li key={i} className="flex gap-2 text-base">
                    <span aria-hidden="true" className="mt-2.5 size-1.5 shrink-0 rounded-full bg-bad" />
                    {teksAlasan(a, idx)}
                  </li>
                ))}
              </ul>
            )}
            <div className="mt-5">
              <TombolJejak judul={`Keputusan ${hasil.nama}`} jejak={hasil.jejak} />
            </div>
          </div>
        ) : (
          <div className="rounded-3xl border border-dashed p-7 text-base text-muted-foreground">
            Keputusan dan alasan mata kuliah yang dipilih muncul di sini.
          </div>
        )}
      </div>
    </div>
  )
}
