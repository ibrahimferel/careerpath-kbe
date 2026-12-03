% kb/schema.pl
% Ringkasan skema fakta (kontrak data). Jangan ubah bentuk predikat tanpa memberi tahu semua anggota.
%
% Kelas dan relasi                                     | Berkas                 | Penanggung jawab
% -----------------------------------------------------|------------------------|-----------------
% matakuliah(Kode, Nama, SKS, Semester, Jenis)         | kb/matakuliah.pl       | Ferel
% prasyarat(MK, MKPrasyarat)                           | kb/prasyarat.pl        | Ferel
% prasyarat_asumsi(MK, MKPrasyarat)                    | kb/prasyarat.pl        | Ferel
% nilai_level(Nilai, Level), nilai_valid/1             | kb/nilai.pl            | Ferel
% batas_sks_pasal51/3, batas_sks_tetap/1               | kb/batas_sks.pl        | Ferel
% mahasiswa(Id, Nama, NRP), lulus(Id, MK, Nilai)       | kb/transkrip/*.pl      | Ferel (M-001), Ferdi (profil uji)
% skill(IdSkill, Nama, Sumber)                         | kb/skill.pl            | Farel
% peran(IdPeran, Nama)                                 | kb/peran.pl            | Farel
% membutuhkan(IdPeran, IdSkill, LevelMin, Kategori)    | kb/peran.pl            | Farel
% mengajarkan(KodeMK, IdSkill, LevelAjar)              | kb/mengajarkan.pl      | Raynald
%
% Konvensi:
%  - Kode mata kuliah: atom huruf kecil format kurikulum, mis. ef234202 (lihat src/kode.pl).
%  - Nilai: atom huruf kecil: a, ab, b, bc, c, d, e.
%  - Setiap berkas fakta memuat komentar sumber dan status: kutipan | penilaian_kelompok | asumsi | dummy | belum_dicek.
%  - "belum lulus" (MK diketahui tidak ada di lulus/3) berbeda dari "data belum tersedia" (tidak ada informasi).
