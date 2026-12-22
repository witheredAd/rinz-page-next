<script setup lang="ts">
import { computed } from 'vue';

export interface GalleryItem {
  src: string;
  caption?: string;
  alt?: string;
}

const props = defineProps<{
  items?: GalleryItem[];
  cols?: number | string;
  caption?: string;
  wide?: boolean;
}>();

const colCount = computed(() => {
  const n = Number(props.cols ?? 2);
  return Number.isFinite(n) && n >= 1 && n <= 3 ? n : 2;
});

function resolveSrc(src: string) {
  if (/^(https?:)?\//.test(src)) return src;
  return `/images/${src}`;
}
</script>

<template>
  <figure class="mdx-gallery" :class="{ 'is-wide': wide }">
    <div class="gallery-grid" :style="{ '--cols': colCount }">
      <template v-if="items && items.length">
        <div v-for="item in items" :key="item.src" class="gallery-cell">
          <div class="cell-frame">
            <img :src="resolveSrc(item.src)" :alt="item.alt || item.caption || item.src" loading="lazy" />
          </div>
          <span v-if="item.caption" class="cell-caption">{{ item.caption }}</span>
        </div>
      </template>
      <slot v-else />
    </div>
    <figcaption v-if="caption" class="gallery-caption">{{ caption }}</figcaption>
  </figure>
</template>

<style lang="scss" scoped>
.mdx-gallery {
  margin: 2rem 0;
  padding: 0;

  &.is-wide {
    @media (min-width: 920px) {
      width: calc(100% + 120px);
      margin-left: -60px;
    }
  }
}

.gallery-grid {
  display: grid;
  grid-template-columns: repeat(var(--cols, 2), minmax(0, 1fr));
  gap: 0.9rem;

  @media (max-width: 640px) {
    grid-template-columns: 1fr;
  }

  :deep(.mdx-figure) {
    margin: 0;
  }
}

.gallery-cell {
  display: flex;
  flex-direction: column;
  gap: 0.45rem;
}

.cell-frame {
  overflow: hidden;
  border-radius: 8px;
  background-color: var(--color-background-soft);

  img {
    display: block;
    width: 100%;
    height: auto;
    margin: 0;
    border: none;
    border-radius: 0;
  }
}

.cell-caption {
  font-size: 0.78rem;
  color: var(--wabi-ink-muted);
  text-align: center;
}

.gallery-caption {
  margin-top: 0.85rem;
  text-align: center;
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 0.84rem;
  color: var(--wabi-ink-muted);
}
</style>
