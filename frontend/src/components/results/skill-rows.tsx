import { LevelMeter } from '@/components/kit/level-meter'
import { StatusBadge } from '@/components/kit/status'
import { TombolJejak } from '@/components/kit/trace'
import { kodeTampil, type IndeksKatalog } from '@/lib/format'
import type { HasilGap, HasilSkill } from '@/lib/types'

function Sumber({ kode, idx }: { kode: string | null; idx: IndeksKatalog }) {
  if (!kode) return <span className="text-muted-foreground">Belum ada</span>
  const mk = idx.mk.get(kode)
  return (
    <span>
      {mk?.nama ?? kodeTampil(kode)}
      <span className="block text-[0.8125rem] text-muted-foreground tnum">{kodeTampil(kode)}</span>
    </span>
  )
}

const kolom =
  'md:grid-cols-[minmax(0,1.6fr)_minmax(0,1.3fr)_minmax(0,1.2fr)_minmax(0,1.5fr)_auto]'

function Kepala({ kolomSumber }: { kolomSumber: string }) {
  return (
    <div
      className={`hidden gap-4 px-1 pb-3 text-[0.8125rem] font-medium text-muted-foreground md:grid ${kolom}`}
    >
      <span>Skill</span>
      <span>Level</span>
      <span>Status</span>
      <span>{kolomSumber}</span>
      <span className="w-[8.5rem]" />
    </div>
  )
}

export function GapRows({ gap, idx }: { gap: HasilGap[]; idx: IndeksKatalog }) {
  if (gap.length === 0)
    return <p className="text-base text-muted-foreground">Peran ini tidak punya skill wajib.</p>
  return (
    <div>
      <Kepala kolomSumber="Dari mata kuliah" />
      <ul className="rows border-y">
        {gap.map((g) => (
          <li key={g.id} className={`grid items-center gap-x-4 gap-y-3 px-1 py-4 ${kolom}`}>
            <div>
              <p className="font-semibold">{g.nama}</p>
              <p className="text-[0.8125rem] text-muted-foreground">Minimum level {g.level_minimum}</p>
            </div>
            <div className="flex items-center gap-3">
              <LevelMeter level={g.level} minimum={g.level_minimum} />
              <span className="text-sm tnum">{g.level === null ? '–' : `Level ${g.level}`}</span>
            </div>
            <div>
              <StatusBadge status={g.status} />
            </div>
            <div className="text-base">
              <Sumber kode={g.kode_mk} idx={idx} />
            </div>
            <div className="md:w-[8.5rem]">
              <TombolJejak judul={`Gap skill ${g.nama}`} jejak={g.jejak} />
            </div>
          </li>
        ))}
      </ul>
    </div>
  )
}

export function SkillRows({ skill, idx }: { skill: HasilSkill[]; idx: IndeksKatalog }) {
  return (
    <div>
      <Kepala kolomSumber="Nilai tertinggi dari" />
      <ul className="rows border-y">
        {skill.map((s) => (
          <li key={s.id} className={`grid items-start gap-x-4 gap-y-3 px-1 py-4 ${kolom}`}>
            <div>
              <p className="font-semibold">{s.nama}</p>
              <p className="mt-1 max-w-[52ch] text-sm text-muted-foreground md:hidden">{s.penjelasan}</p>
            </div>
            <div className="flex items-center gap-3">
              <LevelMeter level={s.level} />
              <span className="text-sm tnum">{s.level === null ? '–' : `Level ${s.level}`}</span>
            </div>
            <div>
              <StatusBadge status={s.status} />
            </div>
            <div className="text-base">
              <Sumber kode={s.kode_mk} idx={idx} />
            </div>
            <div className="md:w-[8.5rem]">
              <TombolJejak judul={`Skill ${s.nama}`} jejak={s.jejak} />
            </div>
          </li>
        ))}
      </ul>
    </div>
  )
}
