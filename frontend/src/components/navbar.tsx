import { useEffect, useState } from 'react'
import { ThemeToggle } from '@/components/kit/theme-toggle'
import { buttonVariants } from '@/components/ui/button'
import { cn } from '@/lib/utils'

const item = [
  { id: 'analisis', label: 'Analisis' },
  { id: 'hasil', label: 'Hasil' },
  { id: 'aturan', label: 'Aturan sistem' },
]

export function Navbar({ adaHasil }: { adaHasil: boolean }) {
  const [aktif, setAktif] = useState('analisis')

  useEffect(() => {
    const io = new IntersectionObserver(
      (es) => es.forEach((e) => e.isIntersecting && setAktif(e.target.id)),
      { rootMargin: '-30% 0px -60% 0px' },
    )
    item.forEach((i) => {
      const el = document.getElementById(i.id)
      if (el) io.observe(el)
    })
    return () => io.disconnect()
  }, [adaHasil])

  return (
    <header className="fixed inset-x-0 top-4 z-30 flex justify-center px-3">
      <nav
        aria-label="Utama"
        className="glass flex max-w-full items-center gap-1 rounded-full p-1.5 shadow-lg shadow-black/10"
      >
        <div className="hidden items-center sm:flex">
          {item
            .filter((i) => i.id !== 'hasil' || adaHasil)
            .map(({ id, label }) => (
              <a
                key={id}
                href={`#${id}`}
                aria-current={aktif === id ? 'location' : undefined}
                className={cn(
                  'flex h-11 items-center rounded-full px-4 text-[0.9375rem] font-semibold transition-colors',
                  aktif === id ? 'bg-accent text-foreground' : 'text-muted-foreground hover:text-foreground',
                )}
              >
                {label}
              </a>
            ))}
        </div>
        <ThemeToggle />
        <a href="#analisis" className={cn(buttonVariants({ size: 'sm' }), 'bg-primary text-primary-foreground')}>
          Analisis transkrip
        </a>
      </nav>
    </header>
  )
}
