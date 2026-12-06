const aturan = [
  ['R1', 'Skill dan level', 'Level skill diambil dari nilai tertinggi pada mata kuliah yang mengajarkannya.'],
  ['R2', 'Gap', 'Level mahasiswa dibandingkan dengan level minimum yang diminta peran.'],
  ['R3', 'Kesiapan', 'Siap bila semua skill wajib terpenuhi, hampir bila kurang satu atau dua, selain itu belum.'],
  ['R4', 'Rekomendasi', 'Mata kuliah yang menutup gap, prasyaratnya lulus, dan totalnya tidak melewati batas SKS.'],
  ['R5', 'What-if', 'Hitung ulang dan urutkan semua peran dengan transkrip yang sama.'],
  ['R6', 'Penjelasan', 'Setiap kesimpulan membawa jejak aturan, fakta, dan hasil hitung antara.'],
] as const

const nilai = [
  ['A, AB', '3'],
  ['B, BC', '2'],
  ['C', '1'],
  ['D', '0'],
  ['E', 'Tidak dihitung'],
] as const

const sks = [
  ['Semester 1 dan 2', '20 SKS'],
  ['IPS di bawah 2,50', '18 SKS'],
  ['IPS 2,50 sampai 2,99', '20 SKS'],
  ['IPS 3,00 sampai 3,49', '22 SKS'],
  ['IPS 3,50 ke atas', '24 SKS'],
] as const

function Tabel({
  judul,
  kolom,
  baris,
  catatan,
}: {
  judul: string
  kolom: [string, string]
  baris: readonly (readonly [string, string])[]
  catatan?: string
}) {
  return (
    <div>
      <h3 className="mb-3 text-lg">{judul}</h3>
      <table className="w-full border-y text-base">
        <thead>
          <tr className="text-left text-[0.8125rem] font-medium text-muted-foreground">
            <th scope="col" className="py-2 pr-4 font-medium">
              {kolom[0]}
            </th>
            <th scope="col" className="py-2 text-right font-medium">
              {kolom[1]}
            </th>
          </tr>
        </thead>
        <tbody className="rows">
          {baris.map(([a, b]) => (
            <tr key={a} className="border-t">
              <th scope="row" className="py-2.5 pr-4 text-left font-normal">
                {a}
              </th>
              <td className="py-2.5 text-right font-semibold tnum">{b}</td>
            </tr>
          ))}
        </tbody>
      </table>
      {catatan && <p className="mt-2 text-[0.8125rem] text-muted-foreground">{catatan}</p>}
    </div>
  )
}

export function RulesSection() {
  return (
    <section id="aturan" aria-labelledby="h-aturan" className="glass mt-12 rounded-3xl p-7 sm:p-10">
      <div className="grid gap-12 lg:grid-cols-12 lg:gap-16">
        <div className="lg:col-span-7">
          <h2 id="h-aturan" className="max-w-[20ch]">
            Enam aturan inferensi
          </h2>
          <p className="mt-4 mb-8 max-w-[62ch] text-lg text-muted-foreground">
            Sistem tidak memprediksi. Setiap hasil berasal dari aturan logika di SWI-Prolog yang
            bisa ditelusuri lewat tombol Jejak aturan.
          </p>
          <ol className="rows border-y">
            {aturan.map(([kode, nama, isi]) => (
              <li key={kode} className="grid gap-x-5 gap-y-1 py-4 sm:grid-cols-[3rem_9rem_minmax(0,1fr)] sm:items-center">
                <span className="grid size-9 place-items-center rounded-full bg-brand/15 text-sm font-extrabold text-brand">{kode}</span>
                <span className="font-semibold">{nama}</span>
                <span className="text-base">{isi}</span>
              </li>
            ))}
          </ol>
        </div>
        <div className="grid content-start gap-10 lg:col-span-5">
          <Tabel judul="Nilai menjadi level skill" kolom={['Nilai', 'Level']} baris={nilai} />
          <Tabel
            judul="Batas SKS per semester"
            kolom={['Kondisi', 'Maksimum']}
            baris={sks}
            catatan="IPS berlaku mulai semester 3. Sumber: Pasal 51 Peraturan Rektor ITS 33/2025."
          />
        </div>
      </div>
    </section>
  )
}
