import { BookOpenCheck, Search } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { ToneBadge } from '@/components/kit/status'
import { TombolJejak } from '@/components/kit/trace'
import { kodeTampil, teksAlasan, type IndeksKatalog } from '@/lib/format'
import type { HasilAnalisis, KeputusanMK } from '@/lib/types'

export function Recommendations({
  hasil,
  idx,
  onPeriksa,
}: {
  hasil: HasilAnalisis
  idx: IndeksKatalog
  onPeriksa: (kode: string) => void
}) {
  const { direkomendasikan, ditolak, batas_sks } = hasil.rekomendasi
  const total = direkomendasikan.reduce((n, m) => n + (m.sks ?? 0), 0)
  const tanpaData = hasil.gap.filter((g) => g.status === 'tidak_diketahui').length

  return (
    <div className="grid gap-12">
      <section aria-labelledby="h-anjur">
        <div className="mb-5 flex flex-wrap items-baseline justify-between gap-x-6 gap-y-1">
          <h3 id="h-anjur" className="text-xl">
            Mata kuliah yang dianjurkan
          </h3>
          <p className="text-base text-muted-foreground tnum">
            {total} dari {batas_sks} SKS terpakai
          </p>
        </div>
        {direkomendasikan.length === 0 ? (
          <p className="max-w-[62ch] rounded-lg bg-secondary p-5 text-base">
            Belum ada mata kuliah yang bisa dianjurkan.
            {tanpaData > 0 &&
              ` ${tanpaData} skill wajib berstatus data belum tersedia karena pemetaan mata kuliah ke skill belum lengkap, jadi tidak ada mata kuliah yang bisa menutupnya.`}
          </p>
        ) : (
          <ul className="grid gap-4 md:grid-cols-2">
            {direkomendasikan.map((m) => (
              <KartuAnjuran key={m.kode} m={m} idx={idx} onPeriksa={onPeriksa} />
            ))}
          </ul>
        )}
      </section>

      {ditolak.length > 0 && (
        <section aria-labelledby="h-tolak">
          <h3 id="h-tolak" className="mb-1 text-xl">
            Mata kuliah yang tidak dianjurkan
          </h3>
          <p className="mb-5 max-w-[62ch] text-base text-muted-foreground">
            Mata kuliah ini mengajarkan skill yang masih kurang, tetapi belum bisa diambil sekarang.
          </p>
          <ul className="rows border-y">
            {ditolak.map((m) => (
              <li key={m.kode} className="grid gap-3 py-5 md:grid-cols-[minmax(0,1fr)_auto] md:items-start">
                <div>
                  <p className="font-semibold">
                    {m.nama} <span className="font-normal text-muted-foreground tnum">· {kodeTampil(m.kode)}</span>
                  </p>
                  <ul className="mt-2 grid gap-1">
                    {m.alasan.map((a, i) => (
                      <li key={i} className="flex gap-2 text-base">
                        <span aria-hidden="true" className="mt-2.5 size-1.5 shrink-0 rounded-full bg-bad" />
                        {teksAlasan(a, idx)}
                      </li>
                    ))}
                  </ul>
                </div>
                <div className="flex flex-wrap gap-2">
                  <Button variant="outline" size="sm" onClick={() => onPeriksa(m.kode)}>
                    <Search aria-hidden="true" />
                    Periksa
                  </Button>
                  <TombolJejak judul={`Keputusan ${m.nama}`} jejak={m.jejak} />
                </div>
              </li>
            ))}
          </ul>
        </section>
      )}
    </div>
  )
}

function KartuAnjuran({
  m,
  idx,
  onPeriksa,
}: {
  m: KeputusanMK
  idx: IndeksKatalog
  onPeriksa: (kode: string) => void
}) {
  return (
    <li className="lift flex flex-col gap-4 rounded-3xl bg-mint p-6">
      <div>
        <ToneBadge tone="ok">
          <BookOpenCheck aria-hidden="true" />
          Dianjurkan
        </ToneBadge>
        <h4 className="mt-3 text-lg leading-snug font-bold">{m.nama}</h4>
        <p className="text-sm text-muted-foreground tnum">
          {kodeTampil(m.kode)} · {m.sks} SKS
        </p>
      </div>
      {m.skill_ditutup && m.skill_ditutup.length > 0 && (
        <div>
          <p className="label mb-1.5">Menutup skill</p>
          <ul className="flex flex-wrap gap-2">
            {m.skill_ditutup.map((s) => (
              <li key={s} className="rounded-full bg-secondary px-3 py-1 text-sm font-medium">
                {idx.skill.get(s)?.nama ?? s}
              </li>
            ))}
          </ul>
        </div>
      )}
      <p className="text-base leading-relaxed">{m.penjelasan}</p>
      <div className="mt-auto flex flex-wrap gap-2 pt-1">
        <Button variant="outline" size="sm" onClick={() => onPeriksa(m.kode)}>
          <Search aria-hidden="true" />
          Periksa
        </Button>
        <TombolJejak judul={`Keputusan ${m.nama}`} jejak={m.jejak} />
      </div>
    </li>
  )
}
