import type { Katalog } from '@/lib/types'

const d = (i: number) => ({ '--i': i }) as React.CSSProperties

export function HeroIntro({ katalog }: { katalog: Katalog | null }) {
  const fakta = katalog
    ? [
      `${katalog.mata_kuliah.length} mata kuliah`,
      `${katalog.skill.length} skill`,
      `${katalog.peran.length} peran karier`,
    ]
    : []
  return (
    <div className="mx-auto max-w-3xl text-center">
      <p
        data-enter
        style={d(0)}
        className="glass mx-auto mb-6 inline-flex h-9 items-center rounded-full px-4 text-sm font-semibold text-muted-foreground"
      >
        Informatika ITS · Sistem berbasis pengetahuan
      </p>
      <h1 data-enter style={d(1)} className="mx-auto max-w-[18ch] text-[clamp(2.25rem,1.2rem+3.6vw,4.25rem)]">
        Skill-gap dan Career Path Advisor untuk mahasiswa Informatika ITS
      </h1>
      <p data-enter style={d(2)} className="mx-auto mt-6 max-w-[52ch] text-lg leading-relaxed text-foreground/80">
        Isi transkrip dan pilih peran yang kamu tuju. Sistem menyimpulkan level skill, gap, kesiapan,
        dan mata kuliah berikutnya, lengkap dengan jejak aturannya.
      </p>
      {fakta.length > 0 && (
        <ul data-enter style={d(3)} className="mt-7 flex flex-wrap justify-center gap-2">
          {fakta.map((f) => (
            <li key={f} className="glass rounded-full px-4 py-1.5 text-sm font-semibold tnum">
              {f}
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}

const langkah = [
  ['Isi profil', 'Masukkan transkrip, semester, dan IPS terakhir.'],
  ['Baca hasil', 'Lihat gap skill, kesiapan, dan mata kuliah yang dianjurkan.'],
  ['Buka jejak', 'Setiap kesimpulan menunjukkan aturan dan fakta yang dipakainya.'],
]

export function CaraBaca() {
  return (
    <ol className="mt-5 grid gap-4 md:grid-cols-3">
      {langkah.map(([judul, isi], i) => (
        <li key={judul} className="glass lift rounded-3xl p-6">
          <span className="grid size-8 place-items-center rounded-full bg-brand/15 text-sm font-bold text-brand tnum">
            {i + 1}
          </span>
          <h2 className="mt-4 text-lg">{judul}</h2>
          <p className="mt-1 text-base text-muted-foreground">{isi}</p>
        </li>
      ))}
    </ol>
  )
}
