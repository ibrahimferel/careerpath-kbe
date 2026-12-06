import { CircleAlert, CircleCheck, CircleHelp, CircleX, type LucideIcon } from 'lucide-react'
import { Badge } from '@/components/ui/badge'
import { cn } from '@/lib/utils'
import type { Kesiapan, StatusGap, StatusSkill } from '@/lib/types'
import { labelKesiapan, labelStatus } from '@/lib/format'

export type Tone = 'ok' | 'warn' | 'bad' | 'idle'

export const toneClass: Record<Tone, string> = {
  ok: 'bg-ok-bg text-ok',
  warn: 'bg-warn-bg text-warn',
  bad: 'bg-bad-bg text-bad',
  idle: 'bg-idle-bg text-idle',
}

export const toneIcon: Record<Tone, LucideIcon> = {
  ok: CircleCheck,
  warn: CircleAlert,
  bad: CircleX,
  idle: CircleHelp,
}

export function toneKesiapan(s: Kesiapan): Tone {
  return s === 'siap' ? 'ok' : s === 'hampir' ? 'warn' : 'bad'
}

export function toneStatus(s: StatusSkill | StatusGap): Tone {
  switch (s) {
    case 'dikuasai':
    case 'terpenuhi':
      return 'ok'
    case 'kurang':
      return 'warn'
    case 'belum_lulus':
      return 'bad'
    case 'tidak_diketahui':
      return 'idle'
  }
}

export function ToneBadge({
  tone,
  children,
  className,
}: {
  tone: Tone
  children: React.ReactNode
  className?: string
}) {
  const Icon = toneIcon[tone]
  return (
    <Badge className={cn('border-0', toneClass[tone], className)}>
      <Icon aria-hidden="true" />
      {children}
    </Badge>
  )
}

export function StatusBadge({ status }: { status: StatusSkill | StatusGap }) {
  return <ToneBadge tone={toneStatus(status)}>{labelStatus[status]}</ToneBadge>
}

export function KesiapanBadge({ status }: { status: Kesiapan }) {
  return <ToneBadge tone={toneKesiapan(status)}>{labelKesiapan[status]}</ToneBadge>
}
