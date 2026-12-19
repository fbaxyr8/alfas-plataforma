import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// Em desenvolvimento, os pedidos a /api seguem para a API Flask (backend/), na porta 5000.
// Assim o browser fala sempre com a mesma origem e não é preciso configurar CORS.
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api': 'http://127.0.0.1:5000',
    },
  },
})
