// Membaca transkrip myITS Academics (PDF) langsung di browser. File tidak dikirim ke server.
// Format baris: "1. EF234103 Aljabar Linier 3 Gasal 2024/2025 / A A" (nilai historis lalu nilai akhir).

export interface BarisPdf {
  kode: string
  nilai: string
  sks: number
  tahun: number
  gasal: boolean
}

export interface HasilPdf {
  baris: { kode: string; nilai: string }[]
  semester: number | null
  ips: number | null
  ipk: number | null
  dilewati: string[]
  jumlahBaris: number
}

const POLA =
  /^\d+\.\s+([A-Z]{2}\d{6})\s+(.+?)\s+(\d)\s+(Gasal|Genap)\s+(\d{4})\/(\d{4})\s*\/\s*([A-E]{1,2})\s+([A-E]{1,2})$/
const BOBOT: Record<string, number> = { a: 4, ab: 3.5, b: 3, bc: 2.5, c: 2, d: 1, e: 0 }

/** Mengelompokkan potongan teks PDF menjadi baris berdasarkan posisi vertikal. */
export function susunBaris(items: { str: string; x: number; y: number }[]): string[] {
  const urut = [...items].sort((a, b) => b.y - a.y || a.x - b.x)
  const baris: { y: number; bagian: { str: string; x: number }[] }[] = []
  for (const it of urut) {
    if (!it.str.trim()) continue
    const b = baris.find((r) => Math.abs(r.y - it.y) <= 2.5)
    if (b) b.bagian.push(it)
    else baris.push({ y: it.y, bagian: [it] })
  }
  return baris.map((r) =>
    r.bagian
      .sort((a, b) => a.x - b.x)
      .map((p) => p.str.trim())
      .join(' ')
      .replace(/\s+/g, ' ')
      .trim(),
  )
}

export function uraiBaris(
  lines: string[],
  normalisasi: (kode: string) => string | null,
): HasilPdf {
  const dapat: BarisPdf[] = []
  const dilewati: string[] = []
  let jumlahBaris = 0
  let ipk: number | null = null

  for (const line of lines) {
    const m = POLA.exec(line)
    if (!m) {
      const t = /IP\s+Tahap\s+Sarjana\s*:?\s*(\d[.,]\d+)/i.exec(line)
      if (t) {
        ipk = Number(t[1].replace(',', '.'))
        continue
      }
      const h = /^.*?\s(\d+)\s+(\d+)\s+(\d\.\d+)$/.exec(line)
      if (h && ipk === null) ipk = Number(h[3])
      continue
    }
    jumlahBaris++
    const kode = normalisasi(m[1])
    if (!kode) {
      dilewati.push(`${m[1]} ${m[2]}`)
      continue
    }
    dapat.push({
      kode,
      nilai: m[8].toLowerCase(),
      sks: Number(m[3]),
      tahun: Number(m[5]),
      gasal: m[4] === 'Gasal',
    })
  }

  // Satu kode hanya sekali: nilai dari semester paling akhir yang dipakai.
  const urutan = (b: BarisPdf) => b.tahun * 2 + (b.gasal ? 0 : 1)
  const terakhir = new Map<string, BarisPdf>()
  for (const b of dapat) {
    const lama = terakhir.get(b.kode)
    if (!lama || urutan(b) >= urutan(lama)) terakhir.set(b.kode, b)
  }
  const unik = [...terakhir.values()]

  const periode = [...new Set(dapat.map(urutan))].sort((a, b) => a - b)
  const semester = periode.length > 0 ? periode.length + 1 : null

  let ips: number | null = null
  if (periode.length > 0) {
    const akhir = periode[periode.length - 1]
    const baru = dapat.filter((b) => urutan(b) === akhir)
    const sks = baru.reduce((n, b) => n + b.sks, 0)
    if (sks > 0) ips = Math.round((baru.reduce((n, b) => n + b.sks * (BOBOT[b.nilai] ?? 0), 0) / sks) * 100) / 100
  }

  return {
    baris: unik.map((b) => ({ kode: b.kode, nilai: b.nilai })),
    semester,
    ips,
    ipk,
    dilewati,
    jumlahBaris,
  }
}

/** Dipanggil dari browser saja: memuat pdf.js secara dinamis agar tidak ikut render server. */
export async function bacaTranskripPdf(
  file: File,
  normalisasi: (kode: string) => string | null,
): Promise<HasilPdf> {
  const pdfjs = await import('pdfjs-dist')
  pdfjs.GlobalWorkerOptions.workerSrc = new URL(
    'pdfjs-dist/build/pdf.worker.min.mjs',
    import.meta.url,
  ).toString()
  const doc = await pdfjs.getDocument({ data: new Uint8Array(await file.arrayBuffer()) }).promise
  const lines: string[] = []
  for (let i = 1; i <= doc.numPages; i++) {
    const page = await doc.getPage(i)
    const isi = await page.getTextContent()
    const items = isi.items.flatMap((it) =>
      'str' in it ? [{ str: it.str, x: it.transform[4], y: it.transform[5] }] : [],
    )
    lines.push(...susunBaris(items))
  }
  return uraiBaris(lines, normalisasi)
}
