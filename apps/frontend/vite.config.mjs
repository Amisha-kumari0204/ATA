import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

export default defineConfig({
  plugins: [react()],
  server: {
    // Make the dev server reachable from outside the container/VM (useful in Docker)
    host: '0.0.0.0',
    port: 3000
  }
});