import { defineConfig } from 'astro/config';

// Static output only: the site has no server code and no runtime data.
export default defineConfig({
  output: 'static',
  build: { format: 'directory' },
});
