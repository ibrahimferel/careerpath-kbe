import { Plus, Trash2 } from 'lucide-react'
import { Button } from '@/components/ui/button'
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select'
import { CourseCombobox } from './course-combobox'
import { nilaiTampil } from '@/lib/format'
import type { MataKuliah } from '@/lib/types'

export interface BarisForm {
  id: string
  kode: string
  nilai: string
}

let counter = 0
export const barisBaru = (kode = '', nilai = ''): BarisForm => ({
  id: `b${++counter}`,
  kode,
  nilai,
})

interface Props {
  baris: BarisForm[]
  onChange: (baris: BarisForm[]) => void
  mataKuliah: MataKuliah[]
  nilai: string[]
  galat: Record<string, string>
}

export function TranscriptEditor({ baris, onChange, mataKuliah, nilai, galat }: Props) {
  const terpakai = new Set(baris.map((b) => b.kode).filter(Boolean))
  const ubah = (id: string, patch: Partial<BarisForm>) =>
    onChange(baris.map((b) => (b.id === id ? { ...b, ...patch } : b)))

  return (
    <div>
      {baris.length === 0 ? (
        <p className="rounded-lg border border-dashed p-4 text-base text-muted-foreground">
          Transkrip kosong. Tambahkan mata kuliah satu per satu, tempel dari teks, atau muat contoh.
        </p>
      ) : (
        <ul
          className="-mx-1 grid max-h-64 gap-3 overflow-y-auto px-1 py-1"
          aria-label="Mata kuliah dalam transkrip"
        >
          {baris.map((b, i) => {
            const err = galat[b.id]
            return (
              <li key={b.id}>
                <div className="grid grid-cols-[minmax(0,1fr)_6rem_2.75rem] items-start gap-2">
                  <CourseCombobox
                    id={`mk-${b.id}`}
                    aria-label={`Mata kuliah baris ${i + 1}`}
                    value={b.kode}
                    onChange={(kode) => ubah(b.id, { kode })}
                    mataKuliah={mataKuliah}
                    terpakai={terpakai}
                    invalid={!!err && !b.kode}
                    describedBy={err ? `err-${b.id}` : undefined}
                  />
                  <Select value={b.nilai} onValueChange={(v) => ubah(b.id, { nilai: v })}>
                    <SelectTrigger
                      id={`nilai-${b.id}`}
                      aria-label={`Nilai baris ${i + 1}`}
                      aria-invalid={(!!err && !b.nilai) || undefined}
                      className="w-full"
                    >
                      <SelectValue placeholder="Nilai" />
                    </SelectTrigger>
                    <SelectContent>
                      {nilai.map((n) => (
                        <SelectItem key={n} value={n}>
                          {nilaiTampil(n)}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                  <Button
                    type="button"
                    variant="ghost"
                    size="icon"
                    className="h-12"
                    aria-label={`Hapus baris ${i + 1}`}
                    onClick={() => onChange(baris.filter((x) => x.id !== b.id))}
                  >
                    <Trash2 aria-hidden="true" />
                  </Button>
                </div>
                {err && (
                  <p id={`err-${b.id}`} className="mt-1.5 text-sm font-medium text-destructive">
                    {err}
                  </p>
                )}
              </li>
            )
          })}
        </ul>
      )}
      <Button
        type="button"
        variant="outline"
        className="mt-3"
        onClick={() => onChange([...baris, barisBaru()])}
      >
        <Plus aria-hidden="true" />
        Tambah mata kuliah
      </Button>
    </div>
  )
}
