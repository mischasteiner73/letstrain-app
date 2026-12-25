import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vitest/config'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  resolve: {
    alias: { '@': fileURLToPath(new URL('./app/javascript', import.meta.url)) },
  },
  test: {
    globals: true,
    environment: 'jsdom',
    include: ['test/javascript/**/*.test.{js,jsx}'],
    setupFiles: ['test/javascript/setup.js'],
  },
})
