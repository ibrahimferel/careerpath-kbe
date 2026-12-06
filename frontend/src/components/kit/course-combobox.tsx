import { useState } from 'react'
import { Check, ChevronsUpDown } from 'lucide-react'
import { Button } from '@/components/ui/button'
import {
  Command,
  CommandEmpty,
  CommandGroup,
  CommandInput,
  CommandItem,
  CommandList,
} from '@/components/ui/command'
import { Popover, PopoverContent, PopoverTrigger } from '@/components/ui/popover'
import { cn } from '@/lib/utils'
import { kodeTampil } from '@/lib/format'
import type { MataKuliah } from '@/lib/types'

interface Props {
  id?: string
  value: string
  onChange: (kode: string) => void
  mataKuliah: MataKuliah[]
  /** Kode yang sudah dipakai di baris lain. */
  terpakai?: Set<string>
  placeholder?: string
  invalid?: boolean
  'aria-label'?: string
  describedBy?: string
}

export function CourseCombobox({
  id,
  value,
  onChange,
  mataKuliah,
  terpakai,
  placeholder = 'Pilih mata kuliah',
  invalid,
  describedBy,
  ...rest
}: Props) {
  const [buka, setBuka] = useState(false)
  const dipilih = mataKuliah.find((m) => m.kode === value)

  return (
    <Popover open={buka} onOpenChange={setBuka}>
      <PopoverTrigger asChild>
        <Button
          id={id}
          type="button"
          variant="outline"
          role="combobox"
          aria-expanded={buka}
          aria-invalid={invalid || undefined}
          aria-describedby={describedBy}
          aria-label={rest['aria-label']}
          className="h-12 w-full min-w-0 justify-between rounded-2xl border-border bg-secondary px-3.5 font-normal hover:bg-accent"
        >
          <span className={cn('min-w-0 truncate text-left', !dipilih && 'text-muted-foreground')}>
            {dipilih ? (
              <>
                <span className="font-semibold tnum">{kodeTampil(dipilih.kode)}</span>
                <span className="text-muted-foreground"> · </span>
                {dipilih.nama}
              </>
            ) : (
              placeholder
            )}
          </span>
          <ChevronsUpDown className="size-4 shrink-0 opacity-60" aria-hidden="true" />
        </Button>
      </PopoverTrigger>
      <PopoverContent align="start" className="w-(--radix-popover-trigger-width) min-w-72 p-0">
        <Command>
          <CommandInput placeholder="Cari kode atau nama" aria-label="Cari mata kuliah" />
          <CommandList className="max-h-72">
            <CommandEmpty>Mata kuliah tidak ditemukan.</CommandEmpty>
            <CommandGroup>
              {mataKuliah.map((m) => {
                const dipakai = terpakai?.has(m.kode) && m.kode !== value
                return (
                  <CommandItem
                    key={m.kode}
                    value={`${m.kode} ${m.nama}`}
                    disabled={dipakai}
                    onSelect={() => {
                      onChange(m.kode)
                      setBuka(false)
                    }}
                  >
                    <Check
                      className={cn('size-4 shrink-0', m.kode === value ? 'opacity-100' : 'opacity-0')}
                      aria-hidden="true"
                    />
                    <span className="min-w-0 flex-1">
                      <span className="block truncate">{m.nama}</span>
                      <span className="block text-[0.8125rem] text-muted-foreground tnum">
                        {kodeTampil(m.kode)} · {m.sks} SKS · semester {m.semester}
                        {dipakai ? ' · sudah ada di transkrip' : ''}
                      </span>
                    </span>
                  </CommandItem>
                )
              })}
            </CommandGroup>
          </CommandList>
        </Command>
      </PopoverContent>
    </Popover>
  )
}
