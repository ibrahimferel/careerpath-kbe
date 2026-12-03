set -e

komit() {
  git add -- "$1"
  if git diff --cached --quiet -- "$1"; then
    echo "lewati (tidak ada perubahan): $1"
  else
    git commit -m "$2" -- "$1"
  fi
}

komit .gitignore                "chore: tambah .gitignore"
komit README.md                 "docs: tambah README (cara menjalankan, struktur repo, keputusan desain)"
komit load.pl                   "feat: tambah load.pl untuk memuat seluruh knowledge base"
komit src/kode.pl               "feat: tambah normalisasi kode mata kuliah (EF4201 -> ef234201)"
komit kb/schema.pl              "docs: tambah ringkasan skema fakta dan konvensi KB"
komit kb/nilai.pl               "feat: tambah skala nilai dan konversi ke level skill (D = 0)"
komit kb/matakuliah.pl          "feat: tambah 111 mata kuliah kurikulum IF ITS semester 1-8"
komit kb/prasyarat.pl           "feat: tambah 51 prasyarat ITS dan asumsi prasyarat Komputasi Awan"
komit kb/batas_sks.pl           "feat: tambah batas SKS Pasal 51 dan opsi batas tetap"
komit kb/transkrip/m001.pl      "feat: tambah transkrip fiktif M-001"
komit kb/skill.pl               "chore: tambah templat skill.pl (untuk Farel)"
komit kb/peran.pl               "chore: tambah templat peran.pl (untuk Farel)"
komit kb/mengajarkan.pl         "chore: tambah templat mengajarkan.pl (untuk Raynald)"
komit rules/README.md           "chore: siapkan folder rules untuk aturan R1-R6"
komit tests/cek_konsistensi.pl  "test: tambah pemeriksaan konsistensi kurikulum, prasyarat, dan transkrip"
komit push.sh                   "chore: tambah skrip commit dan push"
