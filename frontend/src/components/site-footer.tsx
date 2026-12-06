export function SiteFooter() {
  return (
    <footer className="mt-12 rounded-3xl bg-sidebar p-7 text-sidebar-foreground sm:p-10">
      <div className="grid gap-8 lg:grid-cols-12">
        <div className="text-white lg:col-span-5">
          <p className="max-w-[46ch] text-base text-white/75">
            Penasihat skill-gap dan jalur karier berbasis aturan untuk mahasiswa Informatika ITS.
            Profil yang kamu isi tidak disimpan di server.
          </p>
        </div>
        <div className="lg:col-span-4">
          <h3 className="text-base text-white">Proyek</h3>
          <p className="mt-3 text-base text-white/75">
            Final Project Rekayasa Sistem Berbasis Pengetahuan (EF234505), topik A4, Opsi A.
            Departemen Teknik Informatika, ITS.
          </p>
        </div>
        <div className="lg:col-span-3">
          <h3 className="text-base text-white">Kelompok</h3>
          <ul className="mt-3 grid gap-1 text-base text-white/75">
            <li>Raynald Ramadhani Fachriansyah</li>
            <li>Ferdian Ardra Hafizhan</li>
            <li>Ibrahim Ferel</li>
            <li>Afarrel Febryan Ghiffari Putra Andy</li>
          </ul>
        </div>
      </div>
      <p className="mt-8 border-t border-white/15 pt-5 text-sm text-white/60">
        © {new Date().getFullYear()} CareerPath-KBE. Transkrip yang dipakai untuk uji adalah data fiktif.
      </p>
    </footer>
  )
}
