import type { Metadata } from 'next'
import './globals.css'

export const metadata: Metadata = {
  title: 'CareerPath: skill-gap dan jalur karier untuk mahasiswa IF ITS',
  description:
    'Penasihat berbasis aturan yang menyimpulkan skill, gap, kesiapan, dan mata kuliah berikutnya dari transkrip mahasiswa Informatika ITS.',
  icons: { icon: '/favicon.svg' },
  openGraph: {
    title: 'CareerPath: skill-gap dan jalur karier untuk mahasiswa IF ITS',
    description: 'Dari transkrip dan peran target ke gap skill, kesiapan, rekomendasi mata kuliah, dan jejak aturan.',
    type: 'website',
  },
}

const initTema = `try{var t=localStorage.getItem('tema');if(t!=='terang')document.documentElement.classList.add('dark')}catch(e){}`

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="id" suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: initTema }} />
      </head>
      <body>{children}</body>
    </html>
  )
}
