import { defineConfig } from 'astro/config';
import vue from '@astrojs/vue';
import mdx from '@astrojs/mdx';
import remarkMath from 'remark-math';
import rehypeCallouts from 'rehype-callouts';
import rehypeStarryNight from 'rehype-starry-night';
import { all } from '@wooorm/starry-night';
import rehypeTypstContent from '@local/rehype-typst-content';
import remarkWikiImage from './vite-plugins/remark-wiki-image/index.ts';
import remarkSimpleNotation from './vite-plugins/remark-simple-notation/index.ts';

export default defineConfig({
  integrations: [
    vue(),
    mdx(),
  ],
  markdown: {
    syntaxHighlight: false,
    remarkPlugins: [
      remarkMath,
      [remarkWikiImage, { noteUrlPrefix: '/note' }],
      remarkSimpleNotation,
    ],
    rehypePlugins: [
      rehypeCallouts,
      rehypeTypstContent,
      [rehypeStarryNight, { grammars: all }],
    ],
  },
  vite: {
    resolve: {
      alias: {
        '@': new URL('./src', import.meta.url).pathname,
      },
    },
    ssr: {
      external: ['@myriaddreamin/typst-ts-node-compiler'],
    },
  },
});
