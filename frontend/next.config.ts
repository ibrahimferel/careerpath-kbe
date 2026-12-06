import type { NextConfig } from 'next'

// Backend Prolog (app/run.pl). Ubah lewat CAREERPATH_API bila port berbeda.
const api = process.env.CAREERPATH_API ?? 'http://127.0.0.1:8080'

const config: NextConfig = {
  async rewrites() {
    return [{ source: '/api/:path*', destination: `${api}/api/:path*` }]
  },
}

export default config
