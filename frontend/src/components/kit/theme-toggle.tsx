import { useEffect, useState } from 'react'
import { Moon, Sun } from 'lucide-react'
import { Button } from '@/components/ui/button'

export function ThemeToggle({ className }: { className?: string }) {
  const [gelap, setGelap] = useState(false)

  // Skrip di layout sudah memasang kelas "dark" sebelum render; selaraskan state dengannya.
  useEffect(() => {
    setGelap(document.documentElement.classList.contains('dark'))
  }, [])

  return (
    <Button
      variant="ghost"
      size="icon"
      className={className}
      aria-label={gelap ? 'Pakai tampilan terang' : 'Pakai tampilan gelap'}
      aria-pressed={gelap}
      onClick={() => {
        const baru = !gelap
        localStorage.setItem('tema', baru ? 'gelap' : 'terang')
        document.documentElement.classList.toggle('dark', baru)
        setGelap(baru)
      }}
    >
      {gelap ? <Sun /> : <Moon />}
    </Button>
  )
}
