<script setup lang="ts">
import { computed } from 'vue';

const props = defineProps<{
  src: string;
  alt?: string;
  caption?: string;
  wide?: boolean;
}>();

const resolvedSrc = computed(() => {
  if (/^(https?:)?\//.test(props.src)) return props.src;
  return `/images/${props.src}`;
});
</script>

<template>
  <figure class="mdx-figure" :class="{ 'is-wide': wide }">
    <div class="figure-frame">
      <img :src="resolvedSrc" :alt="alt || caption || src" loading="lazy" />
    </div>
    <figcaption v-if="caption" class="figure-caption">
      {{ caption }}
    </figcaption>
  </figure>
</template>

<style lang="scss" scoped>
.mdx-figure {
  margin: 2rem 0;
  padding: 0;

  &.is-wide {
    @media (min-width: 920px) {
      width: calc(100% + 120px);
      margin-left: -60px;
    }
  }
}

.figure-frame {
  overflow: hidden;
  border-radius: 10px;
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

.figure-caption {
  margin-top: 0.7rem;
  text-align: center;
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 0.84rem;
  line-height: 1.6;
  color: var(--wabi-ink-muted);
}
</style>
