import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';

export default defineConfig({
  plugins: [sveltekit()],
  server: {
    host: '0.0.0.0',
    port: 5179,
    allowedHosts: ['spiderpanda.online', 'www.spiderpanda.online'],
  },
  preview: {
    host: '0.0.0.0',
    port: 4173,
    allowedHosts: ['spiderpanda.online', 'www.spiderpanda.online'],
  },
});
