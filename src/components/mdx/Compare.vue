<script setup lang="ts">
const props = defineProps<{
  left: string;
  right: string;
  leftLabel?: string;
  rightLabel?: string;
  caption?: string;
  wide?: boolean;
}>();

function resolveSrc(src: string) {
  if (/^(https?:)?\//.test(src)) return src;
  return `/images/${src}`;
}
</script>

<template>
  <figure class="mdx-compare" :class="{ 'is-wide': wide }">
    <div class="compare-grid">
      <div class="compare-side">
        <div class="side-frame">
          <img :src="resolveSrc(props.left)" :alt="leftLabel || left" loading="lazy" />
        </div>
        <span v-if="leftLabel" class="side-label">{{ leftLabel }}</span>
      </div>
      <div class="compare-side">
        <div class="side-frame">
          <img :src="resolveSrc(props.right)" :alt="rightLabel || right" loading="lazy" />
        </div>
        <span v-if="rightLabel" class="side-label">{{ rightLabel }}</span>
      </div>
    </div>
    <figcaption v-if="caption" class="compare-caption">{{ caption }}</figcaption>
  </figure>
</template>

<style lang="scss" scoped>
.mdx-compare {
  margin: 2rem 0;
  padding: 0;

  &.is-wide {
    @media (min-width: 920px) {
      width: calc(100% + 120px);
      margin-left: -60px;
    }
  }
}

.compare-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 0.9rem;

  @media (max-width: 640px) {
    grid-template-columns: 1fr;
  }
}

.compare-side {
  display: flex;
  flex-direction: column;
  gap: 0.45rem;
}

.side-frame {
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

.side-label {
  font-family: var(--wabi-mono);
  font-size: 0.74rem;
  color: var(--wabi-ink-muted);
  text-align: center;
  letter-spacing: 0.02em;
}

.compare-caption {
  margin-top: 0.85rem;
  text-align: center;
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 0.84rem;
  color: var(--wabi-ink-muted);
}
</style>
