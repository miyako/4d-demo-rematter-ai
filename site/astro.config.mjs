import { defineConfig } from 'astro/config';

// Static output only: the site has no server code and no runtime data.
// The assets folder is "assets" (not "_astro"): the artifact server reserves names that start with "_".
export default defineConfig({
  output: 'static',
  build: { format: 'directory', assets: 'assets' },
});
