import { cn } from '@/lib/utils'

/** Tiga segmen untuk level 1 sampai 3. Garis tegak menandai level minimum. */
export function LevelMeter({
  level,
  minimum,
  className,
}: {
  level: number | null
  minimum?: number
  className?: string
}) {
  const nilai = level ?? 0
  const label =
    level === null
      ? 'Belum ada level'
      : `Level ${level} dari 3${minimum ? `, minimum ${minimum}` : ''}`
  return (
    <span role="img" aria-label={label} className={cn('flex items-center gap-1', className)}>
      {[1, 2, 3].map((n) => {
        const terisi = n <= nilai
        const kurang = minimum !== undefined && terisi && nilai < minimum
        return (
          <span
            key={n}
            className={cn(
              'relative h-2 w-9 rounded-full',
              terisi ? (kurang ? 'bg-warn' : 'bg-brand') : 'bg-border',
            )}
          >
            {minimum === n && (
              <span className="absolute -top-1 -bottom-1 right-0 w-0.5 rounded-full bg-foreground" />
            )}
          </span>
        )
      })}
    </span>
  )
}
