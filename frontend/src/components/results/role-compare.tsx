import { ArrowRight } from 'lucide-react'
import { KesiapanBadge } from '@/components/kit/status'
import { cn } from '@/lib/utils'
import type { IndeksKatalog } from '@/lib/format'
import type { HasilAnalisis, RingkasanPeran } from '@/lib/types'

function selisihTeks(n: number) {
  if (n < 0) return `${Math.abs(n)} skill wajib lebih sedikit yang belum terpenuhi`
  if (n > 0) return `${n} skill wajib lebih banyak yang belum terpenuhi`
  return 'jumlah skill wajib yang belum terpenuhi sama'
}

export function RoleCompare({ hasil, idx }: { hasil: HasilAnalisis; idx: IndeksKatalog }) {
  const { peringkat, paling_cocok } = hasil.perbandingan
  const w = hasil.what_if
  const namaSkill = (id: string) => idx.skill.get(id)?.nama ?? id

  return (
    <div className="grid gap-12">
      <section aria-labelledby="h-rank">
        <h3 id="h-rank" className="mb-1 text-xl">
          Peringkat semua peran
        </h3>
        <p className="mb-5 max-w-[62ch] text-base text-muted-foreground">
          Diurutkan dari skill wajib belum terpenuhi paling sedikit, lalu data belum tersedia paling
          sedikit, lalu skill preferensi terpenuhi paling banyak.
        </p>
        <ol className="rows border-y">
          {peringkat.map((p, i) => (
            <BarisPeran
              key={p.id}
              nomor={i + 1}
              p={p}
              target={p.id === hasil.target}
              terbaik={paling_cocok?.id === p.id}
            />
          ))}
        </ol>
      </section>

      {w && (
        <section aria-labelledby="h-whatif" className="rounded-3xl bg-lav p-7">
          <h3 id="h-whatif" className="text-xl">
            Jika target diganti
          </h3>
          <p className="mt-3 flex flex-wrap items-center gap-x-3 gap-y-1 text-lg font-semibold">
            {w.asal.nama}
            <ArrowRight className="size-5 text-muted-foreground" aria-label="menjadi" role="img" />
            {w.baru.nama}
          </p>
          <p className="mt-2 text-base">
            Dengan transkrip yang sama, ada {selisihTeks(w.selisih)}. Status berubah dari{' '}
            <strong>{labelRingkas(w.asal)}</strong> menjadi <strong>{labelRingkas(w.baru)}</strong>.
          </p>
          <div className="mt-5 grid gap-5 sm:grid-cols-2">
            <DaftarSkill judul={`Hanya dibutuhkan ${w.asal.nama}`} ids={w.hanya_asal} nama={namaSkill} />
            <DaftarSkill judul={`Hanya dibutuhkan ${w.baru.nama}`} ids={w.hanya_baru} nama={namaSkill} />
          </div>
        </section>
      )}
    </div>
  )
}

const labelRingkas = (p: RingkasanPeran) =>
  p.status === 'siap' ? 'siap' : p.status === 'hampir' ? 'hampir siap' : 'belum siap'

function DaftarSkill({
  judul,
  ids,
  nama,
}: {
  judul: string
  ids: string[]
  nama: (id: string) => string
}) {
  return (
    <div>
      <h4 className="text-base font-bold">{judul}</h4>
      {ids.length === 0 ? (
        <p className="mt-2 text-base text-muted-foreground">Tidak ada.</p>
      ) : (
        <ul className="mt-2 grid gap-1.5">
          {ids.map((id) => (
            <li key={id} className="text-base">
              {nama(id)}
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}

function BarisPeran({
  nomor,
  p,
  target,
  terbaik,
}: {
  nomor: number
  p: RingkasanPeran
  target: boolean
  terbaik: boolean
}) {
  return (
    <li className="grid gap-3 py-5 sm:grid-cols-[2.5rem_minmax(0,1fr)_auto] sm:items-center sm:gap-5">
      <span className="font-heading text-2xl font-bold text-muted-foreground tnum" aria-hidden="true">
        {nomor}
      </span>
      <div>
        <p className="flex flex-wrap items-center gap-2 text-lg font-semibold">
          <span className="sr-only">Peringkat {nomor}: </span>
          {p.nama}
          {terbaik && (
            <span className="rounded-full bg-primary px-2.5 py-0.5 text-[0.8125rem] font-semibold text-primary-foreground">
              Paling cocok
            </span>
          )}
          {target && (
            <span className="rounded-full border px-2.5 py-0.5 text-[0.8125rem] font-semibold">
              Target kamu
            </span>
          )}
        </p>
        <p className="mt-1 text-base text-muted-foreground tnum">
          {p.jumlah_belum_terpenuhi} skill wajib belum terpenuhi
          {p.jumlah_tidak_diketahui > 0 && `, ${p.jumlah_tidak_diketahui} di antaranya data belum tersedia`}
          {p.preferensi_total > 0 && ` · preferensi ${p.preferensi_terpenuhi} dari ${p.preferensi_total}`}
        </p>
      </div>
      <div className={cn('sm:justify-self-end')}>
        <KesiapanBadge status={p.status} />
      </div>
    </li>
  )
}
