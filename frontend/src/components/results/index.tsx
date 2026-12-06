import { useState } from 'react'
import { Info } from 'lucide-react'
import { Alert, AlertDescription, AlertTitle } from '@/components/ui/alert'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs'
import { CourseCheck } from './course-check'
import { Recommendations } from './recommendations'
import { RoleCompare } from './role-compare'
import { GapRows, SkillRows } from './skill-rows'
import { Summary } from './summary'
import type { IndeksKatalog } from '@/lib/format'
import type { HasilAnalisis, Katalog, Profil } from '@/lib/types'

export interface PermintaanTersimpan {
  profil: Profil
  target: string
}

const trigger =
  'h-11 flex-none rounded-full px-5 text-base font-bold data-active:bg-primary! data-active:text-primary-foreground! data-active:shadow-none'

export function Results({
  katalog,
  idx,
  hasil,
  permintaan,
}: {
  katalog: Katalog
  idx: IndeksKatalog
  hasil: HasilAnalisis
  permintaan: PermintaanTersimpan
}) {
  const [tab, setTab] = useState('gap')
  const [kodeCek, setKodeCek] = useState('')
  const namaPeran = idx.peran.get(hasil.target)?.nama ?? hasil.target
  const tanpaPemetaan = katalog.status_kb.skill_tanpa_pemetaan

  const periksa = (kode: string) => {
    setKodeCek(kode)
    setTab('cek')
  }

  return (
    <section id="hasil" aria-labelledby="h-hasil" className="mt-12">
      <div>
        <h2 id="h-hasil" className="mb-6 max-w-[24ch]">
          Hasil analisis untuk {namaPeran}
        </h2>

        {(hasil.sementara || tanpaPemetaan > 0) && (
          <Alert className="mb-8">
            <Info aria-hidden="true" />
            <AlertTitle className="text-base font-bold">
              {hasil.sementara ? 'Hasil memakai data contoh sementara' : 'Pemetaan mata kuliah belum lengkap'}
            </AlertTitle>
            <AlertDescription className="text-base">
              {hasil.sementara
                ? 'Skill, peran, dan pemetaan mata kuliah di server ini masih fixture pengujian, belum data final. '
                : `${tanpaPemetaan} dari ${katalog.status_kb.jumlah_skill} skill belum punya mata kuliah pengajar, sehingga statusnya data belum tersedia dan hasil belum mencerminkan kompetensi mahasiswa. `}
              {katalog.status_kb.catatan}
            </AlertDescription>
          </Alert>
        )}

        <Summary hasil={hasil} namaPeran={namaPeran} />

        <Tabs value={tab} onValueChange={setTab} className="mt-8 gap-6">
          <TabsList className="h-auto w-fit max-w-full justify-start overflow-x-auto glass rounded-full p-1.5">
            <TabsTrigger value="gap" className={trigger}>
              Gap skill
            </TabsTrigger>
            <TabsTrigger value="rekomendasi" className={trigger}>
              Mata kuliah
            </TabsTrigger>
            <TabsTrigger value="peran" className={trigger}>
              Perbandingan peran
            </TabsTrigger>
            <TabsTrigger value="skill" className={trigger}>
              Semua skill
            </TabsTrigger>
            <TabsTrigger value="cek" className={trigger}>
              Periksa mata kuliah
            </TabsTrigger>
          </TabsList>

          <TabsContent value="gap" className="glass rounded-3xl p-6 sm:p-8">
            <h3 className="mb-1 text-xl">Skill wajib untuk {namaPeran}</h3>
            <p className="mb-5 max-w-[62ch] text-base text-muted-foreground">
              Level dihitung dari nilai tertinggi pada mata kuliah pengajar skill tersebut.
            </p>
            <GapRows gap={hasil.gap} idx={idx} />
          </TabsContent>
          <TabsContent value="rekomendasi" className="glass rounded-3xl p-6 sm:p-8">
            <Recommendations hasil={hasil} idx={idx} onPeriksa={periksa} />
          </TabsContent>
          <TabsContent value="peran" className="glass rounded-3xl p-6 sm:p-8">
            <RoleCompare hasil={hasil} idx={idx} />
          </TabsContent>
          <TabsContent value="skill" className="glass rounded-3xl p-6 sm:p-8">
            <h3 className="mb-1 text-xl">Skill yang disimpulkan dari transkrip</h3>
            <p className="mb-5 max-w-[62ch] text-base text-muted-foreground">
              Semua skill di basis pengetahuan, tidak hanya yang dibutuhkan peran target.
            </p>
            <SkillRows skill={hasil.skill} idx={idx} />
          </TabsContent>
          <TabsContent value="cek" className="glass rounded-3xl p-6 sm:p-8">
            <CourseCheck
              katalog={katalog}
              idx={idx}
              profil={permintaan.profil}
              target={permintaan.target}
              namaPeran={namaPeran}
              kodeAwal={kodeCek}
            />
          </TabsContent>
        </Tabs>
      </div>
    </section>
  )
}
