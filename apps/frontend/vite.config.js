import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    port: 8081,
    open: true,
    allowedHosts: ['gglife-application-frontend1-805921165503.us-east4.run.app', 'localhost', 'https://gglife-application-backend-805921165503.us-east4.run.app']
  }
})