import { useRef, useState } from 'react'
import { FileDown, FileUp, Loader2, Play } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Card, CardContent, CardHeader, CardTitle } from '@/components/ui/card'
import { Input } from '@/components/ui/input'
import { Label } from '@/components/ui/label'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { Separator } from '@/components/ui/separator'
import { PasteDialog } from '@/components/kit/paste-dialog'
import { barisBaru, TranscriptEditor, type BarisForm } from '@/components/kit/transcript-editor'
import { api, ApiError } from '@/lib/api'
import { normalisasiKode, type IndeksKatalog } from '@/lib/format'
import { bacaTranskripPdf } from '@/lib/transkrip-pdf'
import type { Katalog, Profil } from '@/lib/types'

export interface PermintaanAnalisis {
  profil: Profil
  target: string
  targetBaru: string | null
}

interface Galat {
  semester?: string
  ips?: string
  target?: string
  baris: Record<string, string>
}

const TANPA_BANDING = 'tanpa'

function Medan({
  id,
  label,
  petunjuk,
  galat,
  children,
}: {
  id: string
  label: string
  petunjuk?: string
  galat?: string
  children: React.ReactNode
}) {
  return (
    <div className="grid content-start gap-2">
      <Label htmlFor={id} className="text-sm font-medium">
        {label}
      </Label>
      {children}
      {galat ? (
        <p id={`err-${id}`} className="text-sm font-medium text-destructive">
          {galat}
        </p>
      ) : (
        petunjuk && <p className="text-[0.8125rem] text-muted-foreground">{petunjuk}</p>
      )}
    </div>
  )
}

export function AnalyzerForm({
  katalog,
  idx,
  onAnalisis,
}: {
  katalog: Katalog
  idx: IndeksKatalog
  onAnalisis: (p: PermintaanAnalisis) => Promise<void>
}) {
  const [semester, setSemester] = useState('')
  const [ips, setIps] = useState('')
  const [target, setTarget] = useState('')
  const [banding, setBanding] = useState(TANPA_BANDING)
  const [baris, setBaris] = useState<BarisForm[]>([])
  const [galat, setGalat] = useState<Galat>({ baris: {} })
  const [sibuk, setSibuk] = useState<'analisis' | 'contoh' | 'pdf' | null>(null)
  const inputPdf = useRef<HTMLInputElement>(null)
  const [status, setStatus] = useState<{ pesan: string; gagal: boolean } | null>(null)

  const muatContoh = async () => {
    setSibuk('contoh')
    setStatus(null)
    try {
      const c = await api.contoh()
      setSemester(String(c.semester))
      setIps(String(c.ips))
      setBaris(c.transkrip.map((t) => barisBaru(t.kode, t.nilai)))
      setGalat({ baris: {} })
      setStatus({
        pesan: `${c.nama} dimuat: semester ${c.semester}, ${c.transkrip.length} mata kuliah. Isi formulir ini bisa diedit.`,
        gagal: false,
      })
    } catch (e) {
      setStatus({ pesan: e instanceof ApiError ? e.message : 'Contoh gagal dimuat.', gagal: true })
    } finally {
      setSibuk(null)
    }
  }

  const unggahPdf = async (file: File | undefined) => {
    if (!file) return
    setSibuk('pdf')
    setStatus(null)
    try {
      const h = await bacaTranskripPdf(file, (k) => normalisasiKode(k, idx.mk))
      if (h.jumlahBaris === 0) {
        setStatus({
          pesan: 'Tidak ada baris mata kuliah yang dikenali. Pakai PDF transkrip dari myITS Academics.',
          gagal: true,
        })
        return
      }
      setBaris(h.baris.map((b) => barisBaru(b.kode, b.nilai)))
      if (h.semester) setSemester(String(h.semester))
      const ip = h.ipk ?? h.ips
      if (ip !== null) setIps(String(ip).replace('.', ','))
      setGalat({ baris: {} })
      const lewat = h.dilewati.length
      setStatus({
        pesan:
          `PDF dibaca di browser: ${h.baris.length} mata kuliah` +
          (h.semester ? `, semester berjalan ${h.semester}` : '') +
          (ip !== null ? `, IP ${String(ip).replace('.', ',')} (${h.ipk !== null ? 'IP Tahap Sarjana' : 'dihitung dari nilai semester terakhir'})` : '') +
          '. Periksa lagi sebelum analisis.' +
          (lewat ? ` ${lewat} mata kuliah tidak ada di kurikulum dan dilewati: ${h.dilewati.join(', ')}.` : ''),
        gagal: false,
      })
    } catch {
      setStatus({ pesan: 'PDF tidak dapat dibaca. Pastikan berkas adalah transkrip PDF yang utuh.', gagal: true })
    } finally {
      setSibuk(null)
      if (inputPdf.current) inputPdf.current.value = ''
    }
  }

  const periksa = (): { galat: Galat; profil?: Profil } => {
    const g: Galat = { baris: {} }
    const sem = /^\d+$/.test(semester.trim()) ? Number(semester) : NaN
    if (!(sem >= 1 && sem <= 14)) g.semester = 'Tulis semester berjalan sebagai angka 1 sampai 14.'
    const ipsNum = Number(ips.trim().replace(',', '.'))
    if (ips.trim() === '' || !Number.isFinite(ipsNum) || ipsNum < 0 || ipsNum > 4)
      g.ips = 'Tulis IPS sebagai angka 0 sampai 4, misalnya 3,14.'
    if (!target) g.target = 'Pilih peran karier yang dituju.'
    const dipakai = new Map<string, string>()
    for (const b of baris) {
      if (!b.kode) g.baris[b.id] = 'Pilih mata kuliahnya.'
      else if (!b.nilai) g.baris[b.id] = 'Pilih nilainya.'
      else if (dipakai.has(b.kode)) g.baris[b.id] = 'Mata kuliah ini sudah ada di baris lain.'
      else dipakai.set(b.kode, b.id)
    }
    const ada = g.semester || g.ips || g.target || Object.keys(g.baris).length > 0
    if (ada) return { galat: g }
    return {
      galat: g,
      profil: {
        semester: sem,
        ips: ipsNum,
        transkrip: baris.map((b) => ({ kode: b.kode, nilai: b.nilai })),
      },
    }
  }

  const kirim = async (e: React.FormEvent) => {
    e.preventDefault()
    const hasil = periksa()
    setGalat(hasil.galat)
    if (!hasil.profil) {
      const jumlah =
        Number(!!hasil.galat.semester) +
        Number(!!hasil.galat.ips) +
        Number(!!hasil.galat.target) +
        Object.keys(hasil.galat.baris).length
      setStatus({ pesan: `Ada ${jumlah} isian yang perlu diperbaiki.`, gagal: true })
      const pertama = hasil.galat.semester
        ? 'semester'
        : hasil.galat.ips
          ? 'ips'
          : hasil.galat.target
            ? 'target'
            : `mk-${Object.keys(hasil.galat.baris)[0]}`
      requestAnimationFrame(() => document.getElementById(pertama)?.focus())
      return
    }
    setSibuk('analisis')
    setStatus({ pesan: 'Menganalisis transkrip…', gagal: false })
    try {
      await onAnalisis({
        profil: hasil.profil,
        target,
        targetBaru: banding === TANPA_BANDING ? null : banding,
      })
      setStatus({ pesan: 'Analisis selesai. Hasil ada di bawah.', gagal: false })
    } catch (err) {
      setStatus({
        pesan: err instanceof ApiError ? err.message : 'Analisis gagal dijalankan.',
        gagal: true,
      })
    } finally {
      setSibuk(null)
    }
  }

  return (
    <Card className="gap-0 glass rounded-3xl py-0 shadow-xl shadow-black/10 ring-0">
      <CardHeader className="gap-1 px-7 pt-7 pb-4">
        <CardTitle>
          <h2 className="text-2xl">Profil dan target karier</h2>
        </CardTitle>
      </CardHeader>
      <CardContent className="px-7 pb-7">
        <form onSubmit={kirim} noValidate className="grid gap-5">
          <div className="grid gap-5 sm:grid-cols-2">
            <Medan id="semester" label="Semester berjalan" galat={galat.semester}>
              <Input
                id="semester"
                inputMode="numeric"
                autoComplete="off"
                value={semester}
                onChange={(e) => setSemester(e.target.value)}
                aria-invalid={!!galat.semester || undefined}
                aria-describedby={galat.semester ? 'err-semester' : undefined}
                placeholder="5"
              />
            </Medan>
            <Medan
              id="ips"
              label="IP (IPK)"
              petunjuk="Bersama semester, menentukan batas SKS."
              galat={galat.ips}
            >
              <Input
                id="ips"
                inputMode="decimal"
                autoComplete="off"
                value={ips}
                onChange={(e) => setIps(e.target.value)}
                aria-invalid={!!galat.ips || undefined}
                aria-describedby={galat.ips ? 'err-ips' : undefined}
                placeholder="3,14"
              />
            </Medan>
            <Medan id="target" label="Peran target" galat={galat.target}>
              <Select value={target} onValueChange={setTarget}>
                <SelectTrigger
                  id="target"
                  className="w-full"
                  aria-invalid={!!galat.target || undefined}
                  aria-describedby={galat.target ? 'err-target' : undefined}
                >
                  <SelectValue placeholder="Pilih peran" />
                </SelectTrigger>
                <SelectContent>
                  {katalog.peran.map((p) => (
                    <SelectItem key={p.id} value={p.id}>
                      {p.nama}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
            </Medan>
            <Medan id="banding" label="Bandingkan dengan peran">
              <Select value={banding} onValueChange={setBanding}>
                <SelectTrigger id="banding" className="w-full">
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value={TANPA_BANDING}>Tidak dibandingkan</SelectItem>
                  {katalog.peran
                    .filter((p) => p.id !== target)
                    .map((p) => (
                      <SelectItem key={p.id} value={p.id}>
                        {p.nama}
                      </SelectItem>
                    ))}
                </SelectContent>
              </Select>
            </Medan>
          </div>

          <Separator />

          <div className="grid gap-3">
            <div className="flex flex-wrap items-end justify-between gap-3">
              <div>
                <p className="text-sm font-medium">Transkrip</p>
                <p className="text-[0.8125rem] text-muted-foreground tnum">
                  {baris.length} mata kuliah
                </p>
              </div>
              <div className="flex flex-wrap gap-2">
                <input
                  ref={inputPdf}
                  type="file"
                  accept="application/pdf,.pdf"
                  className="sr-only"
                  tabIndex={-1}
                  aria-label="Berkas transkrip PDF"
                  onChange={(e) => unggahPdf(e.target.files?.[0])}
                />
                <Button
                  type="button"
                  variant="outline"
                  size="sm"
                  onClick={() => inputPdf.current?.click()}
                  disabled={sibuk !== null}
                >
                  {sibuk === 'pdf' ? (
                    <Loader2 className="animate-spin" aria-hidden="true" />
                  ) : (
                    <FileUp aria-hidden="true" />
                  )}
                  Unggah PDF
                </Button>
                <PasteDialog
                  idx={idx}
                  nilai={katalog.nilai}
                  onTerapkan={(b) => {
                    setBaris(b.map((x) => barisBaru(x.kode, x.nilai)))
                    setGalat((g) => ({ ...g, baris: {} }))
                  }}
                />
                <Button
                  type="button"
                  variant="secondary"
                  size="sm"
                  onClick={muatContoh}
                  disabled={sibuk !== null}
                >
                  {sibuk === 'contoh' ? (
                    <Loader2 className="animate-spin" aria-hidden="true" />
                  ) : (
                    <FileDown aria-hidden="true" />
                  )}
                  Muat contoh M-001
                </Button>
              </div>
            </div>
            <TranscriptEditor
              baris={baris}
              onChange={setBaris}
              mataKuliah={katalog.mata_kuliah}
              nilai={katalog.nilai}
              galat={galat.baris}
            />
          </div>

          <div className="grid gap-3">
            <Button type="submit" size="lg" disabled={sibuk !== null} className="w-full sm:w-fit">
              {sibuk === 'analisis' ? (
                <Loader2 className="animate-spin" aria-hidden="true" />
              ) : (
                <Play aria-hidden="true" />
              )}
              Analisis transkrip
            </Button>
            <p
              role="status"
              aria-live="polite"
              className={
                status?.gagal
                  ? 'min-h-6 text-sm font-medium text-destructive'
                  : 'min-h-6 text-sm text-muted-foreground'
              }
            >
              {status?.pesan}
            </p>
          </div>
        </form>
      </CardContent>
    </Card>
  )
}
