import { Card } from '@/components/ui/card'
import { TombolJejak } from '@/components/kit/trace'
import { toneClass, toneIcon, toneKesiapan } from '@/components/kit/status'
import { cn } from '@/lib/utils'
import { labelKesiapan } from '@/lib/format'
import type { HasilAnalisis } from '@/lib/types'

export function Summary({ hasil, namaPeran }: { hasil: HasilAnalisis; namaPeran: string }) {
  const tone = toneKesiapan(hasil.kesiapan.status)
  const Ikon = toneIcon[tone]
  const terpenuhi = hasil.gap.filter((g) => g.status === 'terpenuhi').length
  const totalSks = hasil.rekomendasi.direkomendasikan.reduce((n, m) => n + (m.sks ?? 0), 0)

  return (
    <div className="grid gap-6 lg:grid-cols-12">
      <div className={cn('rounded-3xl p-7 sm:p-9 lg:col-span-7', toneClass[tone])}>
        <p className="flex items-center gap-2 text-sm font-semibold">
          <Ikon className="size-5" aria-hidden="true" />
          Status kesiapan
        </p>
        <p className="mt-3 text-5xl leading-none font-extrabold tracking-tight sm:text-6xl">
          {labelKesiapan[hasil.kesiapan.status]}
        </p>
        <p className="mt-1 text-lg font-semibold">sebagai {namaPeran}</p>
        <p className="mt-4 max-w-[62ch] text-base leading-relaxed text-foreground">
          {hasil.kesiapan.penjelasan}
        </p>
        <div className="mt-6">
          <TombolJejak judul={`Kesiapan sebagai ${namaPeran}`} jejak={hasil.kesiapan.jejak} />
        </div>
      </div>

      <dl className="grid grid-cols-3 gap-4 lg:col-span-5 lg:grid-cols-1">
        <Stat
          warna="bg-lav" label="Skill wajib terpenuhi"
          nilai={`${terpenuhi}`}
          satuan={`dari ${hasil.gap.length}`}
        />
        <Stat
          warna="bg-mint" label="Mata kuliah dianjurkan"
          nilai={`${hasil.rekomendasi.direkomendasikan.length}`}
          satuan={`${totalSks} SKS`}
        />
        <Stat warna="bg-sky" label="Batas SKS semester ini" nilai={`${hasil.rekomendasi.batas_sks}`} satuan="SKS" />
      </dl>
    </div>
  )
}

function Stat({ label, nilai, satuan, warna }: { label: string; nilai: string; satuan: string; warna: string }) {
  return (
    <Card className={`justify-center gap-1 rounded-3xl border-0 p-6 shadow-none ring-0 ${warna}`}>
      <dt className="text-sm font-semibold">{label}</dt>
      <dd className="flex flex-wrap items-baseline gap-x-2">
        <span className="text-4xl font-extrabold tnum">{nilai}</span>
        <span className="text-base font-medium tnum">{satuan}</span>
      </dd>
    </Card>
  )
}
