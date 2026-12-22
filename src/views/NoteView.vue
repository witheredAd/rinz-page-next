<script setup lang="ts">
import { useMathFontCSS } from '@/stores/MathFontCSSLazyLoader';
import { useStarryNightCSS } from '@/stores/StarryNightCSSLoader';
import { mdxComponents } from '@/components/mdx';
import { computed, defineAsyncComponent } from 'vue';
import { RouterLink } from 'vue-router';
import { noteMap } from 'virtual:note-config';

useMathFontCSS();
useStarryNightCSS();

const props = defineProps<{
  noteName: string;
  folder: string;
}>();

const noteMeta = computed(() => {
  const notes = noteMap[props.folder];
  if (!notes) return null;
  return notes.find((n) => n.path === `${props.folder}/${props.noteName}`)?.meta;
});

const noteTitle = computed(() => {
  return noteMeta.value?.title || props.noteName.replace(/\.(md|mdx)$/, '');
});

const noteTag = computed(() => {
  return noteMeta.value?.SpecTag || props.folder;
});

const formattedDate = computed(() => {
  return noteMeta.value?.date ? noteMeta.value.date.replace(/\//g, '.') : '';
});

const noteContent = computed(() => {
  const noteName = props.noteName;
  const noteFolder = props.folder;
  if (noteName.endsWith('mdx')) {
    return defineAsyncComponent(
      () => import(`../notes/${noteFolder}/${noteName.slice(0, noteName.length - 4)}.mdx`)
    );
  } else if (noteName.endsWith('md')) {
    return defineAsyncComponent(
      () => import(`../notes/${noteFolder}/${noteName.slice(0, noteName.length - 3)}.md`)
    );
  }
  return undefined;
});

function scrollToTop() {
  window.scrollTo({ top: 0, behavior: 'smooth' });
}
</script>

<template>
  <article class="note-page">
    <header class="note-header">
      <div class="note-topbar">
        <RouterLink to="/" class="back-link">
          <span class="back-arrow" aria-hidden="true">←</span>
          <span>Index</span>
        </RouterLink>

        <div class="note-meta">
          <span>{{ noteTag }}</span>
          <span v-if="formattedDate" class="meta-sep" aria-hidden="true">·</span>
          <time v-if="formattedDate" class="meta-date">{{ formattedDate }}</time>
        </div>
      </div>

      <h1 class="note-title">{{ noteTitle }}</h1>
    </header>

    <div class="note-prose">
      <component :is="noteContent" :components="mdxComponents" />
    </div>

    <footer class="note-footer">
      <RouterLink to="/" class="footer-link">← Index</RouterLink>
      <button type="button" class="top-btn" @click="scrollToTop">Top ↑</button>
    </footer>
  </article>
</template>

<style lang="scss" scoped>
.note-page {
  max-width: 700px;
  margin: 0 auto;
  padding: 3.5rem 1.75rem 5.5rem;

  @media (max-width: 640px) {
    padding: 2rem 1.25rem 3.5rem;
  }
}

.note-header {
  margin-bottom: 2.75rem;
}

.note-topbar {
  display: flex;
  flex-wrap: wrap;
  align-items: baseline;
  justify-content: space-between;
  gap: 0.75rem 1.25rem;
  margin-bottom: 1.85rem;
  font-size: 0.8rem;
  color: var(--wabi-ink-muted);
}

.back-link {
  display: inline-flex;
  align-items: center;
  gap: 0.35rem;
  color: var(--wabi-ink-muted);
  text-decoration: none;
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 0.9rem;
  transition: color 0.2s ease;

  .back-arrow {
    font-style: normal;
    display: inline-block;
    transition: transform 0.22s cubic-bezier(0.22, 1, 0.36, 1);
  }

  &:hover {
    color: var(--color-heading);

    .back-arrow {
      transform: translateX(-3px);
    }
  }
}

.note-meta {
  display: inline-flex;
  align-items: baseline;
  gap: 0.5rem;
}

.meta-sep {
  opacity: 0.4;
}

.meta-date {
  font-family: var(--wabi-mono);
  font-size: 0.76rem;
  font-variant-numeric: tabular-nums;
}

.note-title {
  margin: 0;
  font-size: 1.9rem;
  font-weight: 600;
  line-height: 1.32;
  letter-spacing: -0.025em;
  color: var(--color-heading);

  @media (max-width: 640px) {
    font-size: 1.5rem;
  }
}

/* --- 正文排版：极净无硬框 + 清晰层次 --- */
.note-prose {
  font-size: 0.97rem;
  line-height: 1.86;
  color: var(--color-text);
  word-break: break-word;

  :deep(h1),
  :deep(h2),
  :deep(h3),
  :deep(h4) {
    font-weight: 600;
    color: var(--color-heading);
    letter-spacing: -0.02em;
  }

  :deep(h1) {
    font-size: 1.55rem;
    line-height: 1.38;
    margin: 2.8rem 0 1rem;
  }

  :deep(h2) {
    font-size: 1.26rem;
    line-height: 1.42;
    margin: 2.75rem 0 0.9rem;
  }

  :deep(h3) {
    font-size: 1.05rem;
    line-height: 1.48;
    margin: 2rem 0 0.65rem;
  }

  :deep(h4) {
    font-size: 0.95rem;
    margin: 1.5rem 0 0.45rem;
  }

  :deep(p) {
    margin: 1.15em 0;
  }

  :deep(strong) {
    font-weight: 600;
    color: var(--color-heading);
  }

  :deep(em) {
    font-family: var(--wabi-serif);
    font-style: italic;
  }

  :deep(ul),
  :deep(ol) {
    padding-left: 1.4rem;
    margin: 1.1rem 0;
  }

  :deep(li) {
    margin: 0.45rem 0;

    &::marker {
      color: var(--wabi-ink-muted);
    }
  }

  :deep(img) {
    display: block;
    margin: 1.85rem auto;
    border-radius: 8px;
  }

  :deep(table) {
    width: 100%;
    border-collapse: collapse;
    margin: 1.75rem 0;
    font-size: 0.89rem;
  }

  :deep(th),
  :deep(td) {
    padding: 0.6rem 0.8rem;
    border-bottom: 1px solid var(--color-border);
    text-align: left;
  }

  :deep(th) {
    font-weight: 500;
    color: var(--color-heading);
    border-bottom-color: var(--color-border-hover);
  }

  :deep(svg.typst-doc) {
    max-width: 100%;
    height: auto;
  }
}

.note-footer {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  margin-top: 4.5rem;
  padding-top: 1.5rem;
  border-top: 1px solid var(--color-border);
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 0.88rem;
}

.footer-link {
  color: var(--wabi-ink-muted);
  text-decoration: none;

  &:hover {
    color: var(--color-heading);
  }
}

.top-btn {
  padding: 0.2rem 0;
  border: none;
  background: transparent;
  font-family: inherit;
  font-style: inherit;
  font-size: inherit;
  color: var(--wabi-ink-muted);
  cursor: pointer;
  transition: color 0.2s ease;

  &:hover {
    color: var(--color-heading);
  }
}
</style>
