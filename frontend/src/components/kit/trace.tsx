import { createContext, useCallback, useContext, useMemo, useState } from 'react'
import { Ban, Calculator, ChevronDown, Database, ListTree } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Collapsible, CollapsibleContent, CollapsibleTrigger } from '@/components/ui/collapsible'
import {
  Sheet,
  SheetContent,
  SheetDescription,
  SheetHeader,
  SheetTitle,
} from '@/components/ui/sheet'
import type { Jejak, Premis } from '@/lib/types'

interface Terbuka {
  judul: string
  jejak: Jejak
}

const TraceContext = createContext<(t: Terbuka) => void>(() => {})

export const useJejak = () => useContext(TraceContext)

export function TraceProvider({ children }: { children: React.ReactNode }) {
  const [buka, setBuka] = useState<Terbuka | null>(null)
  const [terbuka, setTerbuka] = useState(false)
  const tampil = useCallback((t: Terbuka) => {
    setBuka(t)
    setTerbuka(true)
  }, [])
  const nilai = useMemo(() => tampil, [tampil])

  return (
    <TraceContext.Provider value={nilai}>
      {children}
      <Sheet open={terbuka} onOpenChange={setTerbuka}>
        <SheetContent className="w-full gap-0 sm:max-w-xl">
          <SheetHeader className="border-b p-6 pr-16">
            <SheetTitle className="font-heading text-xl">Jejak aturan</SheetTitle>
            <SheetDescription className="text-base">
              {buka?.judul}. Aturan dan fakta yang dipakai sistem untuk sampai ke kesimpulan ini.
            </SheetDescription>
          </SheetHeader>
          <div className="flex-1 overflow-y-auto p-6">
            <Legenda />
            {buka && <PohonJejak jejak={buka.jejak} dalam={0} />}
          </div>
        </SheetContent>
      </Sheet>
    </TraceContext.Provider>
  )
}

const jenisInfo = {
  fakta: { Ikon: Database, label: 'Fakta dari basis pengetahuan' },
  tidak_ada: { Ikon: Ban, label: 'Fakta yang dicari tetapi tidak ada' },
  hasil: { Ikon: Calculator, label: 'Hasil hitung antara' },
} as const

function Legenda() {
  return (
    <ul className="mb-6 grid gap-2 rounded-lg bg-secondary p-4 text-sm">
      {(Object.keys(jenisInfo) as (keyof typeof jenisInfo)[]).map((j) => {
        const { Ikon, label } = jenisInfo[j]
        return (
          <li key={j} className="flex items-center gap-2.5">
            <Ikon className="size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
            {label}
          </li>
        )
      })}
      <li className="flex items-center gap-2.5">
        <ListTree className="size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
        Aturan lain yang menjadi dasar (bisa dibuka)
      </li>
    </ul>
  )
}

function PohonJejak({ jejak, dalam }: { jejak: Jejak; dalam: number }) {
  return (
    <div className={dalam > 0 ? 'ml-3 border-l pl-4' : ''}>
      <div className="mb-3">
        <span className="inline-flex h-6 items-center rounded-full bg-primary px-2.5 text-[0.8125rem] font-semibold text-primary-foreground">
          Aturan {jejak.aturan.toUpperCase()}
        </span>
        <p className="mt-2 font-mono text-sm leading-relaxed [overflow-wrap:anywhere] text-foreground">
          {jejak.kesimpulan}
        </p>
      </div>
      <ul className="grid gap-2">
        {jejak.premis.map((p, i) => (
          <PremisBaris key={i} premis={p} dalam={dalam} />
        ))}
      </ul>
    </div>
  )
}

function PremisBaris({ premis, dalam }: { premis: Premis; dalam: number }) {
  if (premis.jenis === 'sub') {
    return (
      <li>
        <Collapsible defaultOpen={dalam < 1}>
          <CollapsibleTrigger asChild>
            <Button
              variant="outline"
              size="sm"
              className="group h-auto min-h-11 w-full justify-between gap-3 py-2 text-left font-normal"
            >
              <span className="flex min-w-0 items-start gap-2.5">
                <ListTree className="mt-0.5 size-4 shrink-0 text-muted-foreground" aria-hidden="true" />
                <span className="min-w-0">
                  <span className="block text-[0.8125rem] font-semibold">
                    Aturan {premis.jejak.aturan.toUpperCase()}
                  </span>
                  <span className="block font-mono text-[0.8125rem] [overflow-wrap:anywhere] whitespace-normal">
                    {premis.jejak.kesimpulan}
                  </span>
                </span>
              </span>
              <ChevronDown className="size-4 shrink-0 transition-transform group-data-[state=open]:rotate-180" />
            </Button>
          </CollapsibleTrigger>
          <CollapsibleContent className="pt-3">
            <PohonJejak jejak={premis.jejak} dalam={dalam + 1} />
          </CollapsibleContent>
        </Collapsible>
      </li>
    )
  }
  const { Ikon, label } = jenisInfo[premis.jenis]
  return (
    <li className="flex items-start gap-2.5">
      <Ikon className="mt-1 size-4 shrink-0 text-muted-foreground" aria-label={label} role="img" />
      <span className="min-w-0 font-mono text-sm leading-relaxed [overflow-wrap:anywhere]">{premis.isi}</span>
    </li>
  )
}

export function TombolJejak({ judul, jejak }: { judul: string; jejak: Jejak }) {
  const buka = useJejak()
  return (
    <Button variant="outline" size="sm" onClick={() => buka({ judul, jejak })}>
      <ListTree aria-hidden="true" />
      Jejak aturan
    </Button>
  )
}
