import { useState } from 'react'
import { ClipboardPaste } from 'lucide-react'
import { Button } from '@/components/ui/button'
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog'
import { Label } from '@/components/ui/label'
import { Textarea } from '@/components/ui/textarea'
import { bacaTeksTranskrip, type IndeksKatalog } from '@/lib/format'
import type { BarisTranskrip } from '@/lib/types'

interface Props {
  idx: IndeksKatalog
  nilai: string[]
  onTerapkan: (baris: BarisTranskrip[]) => void
}

export function PasteDialog({ idx, nilai, onTerapkan }: Props) {
  const [buka, setBuka] = useState(false)
  const [teks, setTeks] = useState('')
  const [galat, setGalat] = useState<string[]>([])

  const terapkan = () => {
    const hasil = bacaTeksTranskrip(teks, idx, nilai)
    if (hasil.galat.length > 0) {
      setGalat(hasil.galat)
      return
    }
    onTerapkan(hasil.baris)
    setBuka(false)
    setTeks('')
    setGalat([])
  }

  return (
    <Dialog open={buka} onOpenChange={setBuka}>
      <DialogTrigger asChild>
        <Button type="button" variant="outline" size="sm">
          <ClipboardPaste aria-hidden="true" />
          Tempel teks
        </Button>
      </DialogTrigger>
      <DialogContent className="sm:max-w-lg">
        <DialogHeader>
          <DialogTitle className="font-heading text-xl">Tempel transkrip dari teks</DialogTitle>
          <DialogDescription className="text-base">
            Tulis satu mata kuliah dan nilai per baris, misalnya EF234104 AB. Kode lama seperti
            EF4201 ikut dikenali. Isi ini menggantikan daftar yang ada.
          </DialogDescription>
        </DialogHeader>
        <div className="grid gap-2">
          <Label htmlFor="teks-transkrip" className="text-sm font-medium">
            Transkrip dalam teks
          </Label>
          <Textarea
            id="teks-transkrip"
            value={teks}
            onChange={(e) => setTeks(e.target.value)}
            rows={8}
            spellCheck={false}
            className="font-mono text-sm"
            aria-invalid={galat.length > 0 || undefined}
            aria-describedby={galat.length ? 'galat-tempel' : undefined}
            placeholder={'EF234104 AB\nEF234201 B'}
          />
          {galat.length > 0 && (
            <ul id="galat-tempel" className="grid gap-1 text-sm font-medium text-destructive">
              {galat.slice(0, 6).map((g) => (
                <li key={g}>{g}</li>
              ))}
              {galat.length > 6 && <li>Dan {galat.length - 6} baris lain.</li>}
            </ul>
          )}
        </div>
        <Button type="button" onClick={terapkan} disabled={!teks.trim()}>
          Pakai transkrip ini
        </Button>
      </DialogContent>
    </Dialog>
  )
}
