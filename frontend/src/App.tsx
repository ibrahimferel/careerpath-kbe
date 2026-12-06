import { useCallback, useEffect, useMemo, useState } from 'react'
import { TriangleAlert } from 'lucide-react'
import { AnalyzerForm, type PermintaanAnalisis } from '@/components/analyzer-form'
import { CaraBaca, HeroIntro } from '@/components/hero-intro'
import { Navbar } from '@/components/navbar'
import LightRays from '@/components/LightRays'
import { TraceProvider } from '@/components/kit/trace'
import { Results, type PermintaanTersimpan } from '@/components/results'
import { RulesSection } from '@/components/rules-section'
import { SiteFooter } from '@/components/site-footer'
import { Alert, AlertDescription, AlertTitle } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Skeleton } from '@/components/ui/skeleton'
import { api, ApiError } from '@/lib/api'
import { indeksKatalog } from '@/lib/format'
import type { HasilAnalisis, Katalog } from '@/lib/types'

export default function App() {
  const [katalog, setKatalog] = useState<Katalog | null>(null)
  const [galatKatalog, setGalatKatalog] = useState<string | null>(null)
  const [hasil, setHasil] = useState<HasilAnalisis | null>(null)
  const [permintaan, setPermintaan] = useState<PermintaanTersimpan | null>(null)

  const muat = useCallback(() => {
    const ac = new AbortController()
    setGalatKatalog(null)
    api
      .katalog(ac.signal)
      .then(setKatalog)
      .catch((e) => {
        if (e instanceof DOMException && e.name === 'AbortError') return
        setGalatKatalog(e instanceof ApiError ? e.message : 'Katalog gagal dimuat.')
      })
    return () => ac.abort()
  }, [])

  useEffect(() => muat(), [muat])

  const idx = useMemo(() => (katalog ? indeksKatalog(katalog) : null), [katalog])

  const analisis = async (p: PermintaanAnalisis) => {
    const h = await api.analisis(p.profil, p.target, p.targetBaru)
    setHasil(h)
    setPermintaan({ profil: p.profil, target: p.target })
    requestAnimationFrame(() =>
      document.getElementById('hasil')?.scrollIntoView({ behavior: 'smooth', block: 'start' }),
    )
  }

  return (
    <TraceProvider>
      <Navbar adaHasil={!!hasil} />
      <main id="utama">
        <a href="#analisis" className="sr-only focus:not-sr-only focus:fixed focus:top-2 focus:left-2 focus:z-50 focus:rounded-full focus:bg-primary focus:px-4 focus:py-2 focus:text-primary-foreground">Lewati ke konten</a>
        <section id="analisis" aria-label="Analisis transkrip" className="glow relative isolate overflow-hidden">
          <div aria-hidden="true" className="absolute inset-x-0 top-0 -z-10 hidden h-[110svh] dark:block">
            <LightRays
              raysOrigin="top-center"
              raysColor="#3b82f6"
              lightSpread={0.8}
              rayLength={1.7}
              rayDensity={1.4}
              raySharpness={0.45}
              glow={0.9}
              haze={0.15}
              intensity={1.05}
              followMouse
              mouseInfluence={0.1}
              cursorShadow={false}
              clickPulse={false}
            />
          </div>
          <div aria-hidden="true" className="absolute inset-x-0 top-0 -z-10 hidden h-[110svh] dark:block">
            <LightRays
              raysOrigin="bottom-center"
              raysColor="#10d9a0"
              lightSpread={1.2}
              rayLength={1.2}
              glow={1.5}
              haze={0.3}
              intensity={1.0}
              followMouse={false}
              cursorShadow={false}
              clickPulse={false}
            />
          </div>
          <div className="mx-auto max-w-[1200px] px-4 pt-36 pb-20 sm:px-8 lg:pt-44">
            <HeroIntro katalog={katalog} />
            <div className="mx-auto mt-12 max-w-5xl" data-enter style={{ '--i': 4 } as React.CSSProperties}>
              {katalog && idx ? (
                <AnalyzerForm katalog={katalog} idx={idx} onAnalisis={analisis} />
              ) : galatKatalog ? (
                <Alert variant="destructive">
                  <TriangleAlert aria-hidden="true" />
                  <AlertTitle className="text-base font-bold">Server Prolog tidak dapat dihubungi</AlertTitle>
                  <AlertDescription className="grid gap-3 text-base">
                    <span>{galatKatalog} Jalankan server dari akar repo, lalu coba lagi.</span>
                    <code className="block rounded-lg bg-secondary p-3 font-mono text-sm break-words text-foreground">
                      swipl -q -s app/run.pl -- contoh 8080
                    </code>
                    <span>
                      <Button variant="outline" onClick={muat}>
                        Coba lagi
                      </Button>
                    </span>
                  </AlertDescription>
                </Alert>
              ) : (
                <Skeleton className="h-[34rem] w-full rounded-3xl" />
              )}
              <CaraBaca />
            </div>
          </div>
        </section>

        <div className="mx-auto max-w-[1200px] px-4 pb-16 sm:px-8">
          {katalog && idx && hasil && permintaan && (
            <Results katalog={katalog} idx={idx} hasil={hasil} permintaan={permintaan} />
          )}
          <RulesSection />
          <SiteFooter />
        </div>
      </main>
    </TraceProvider>
  )
}
