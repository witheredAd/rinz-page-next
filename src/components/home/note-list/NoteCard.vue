<script setup lang="ts">
import { computed } from 'vue';

const props = defineProps<{
  title: string;
  content: string;
  url?: string;
  specTag: string;
  date?: string;
  color?: string;
  index?: number;
}>();

const cleanContent = computed(() => {
  if (!props.content) return '';
  return props.content
    .replace(/!\[\[[^\]]+\]\]/g, '')
    .replace(/\[![a-zA-Z]+\]\s*/g, '')
    .replace(/\s+/g, ' ')
    .trim();
});

const formattedDate = computed(() => {
  if (!props.date) return '';
  return props.date.replace(/\//g, '.');
});

const formattedIndex = computed(() => {
  if (props.index === undefined) return '';
  return String(props.index).padStart(2, '0');
});

const dotColor = computed(() => props.color || '#8c8377');
</script>

<template>
  <component
    :is="url ? 'a' : 'article'"
    :href="url"
    class="wabi-card"
    :style="{ '--tone': dotColor }"
  >
    <div class="card-meta">
      <span class="meta-left">
        <span v-if="formattedIndex" class="card-index">{{ formattedIndex }}</span>
        <span class="category-dot" aria-hidden="true"></span>
        <span class="category-name">{{ specTag }}</span>
      </span>
      <time v-if="formattedDate" class="card-date">{{ formattedDate }}</time>
    </div>

    <h3 class="card-title">
      <span class="title-text">{{ title }}</span>
    </h3>

    <p v-if="cleanContent" class="card-desc">
      {{ cleanContent }}
    </p>
    <p v-else class="card-desc is-empty">
      暂无摘要
    </p>
  </component>
</template>

<style lang="scss" scoped>
.wabi-card {
  display: flex;
  flex-direction: column;
  height: 100%;
  padding: 1.65rem 0.75rem 1.85rem;
  margin: 0 -0.75rem;
  border-bottom: 1px solid var(--color-border);
  border-radius: 2px;
  text-decoration: none;
  color: var(--color-heading);
  cursor: pointer;
  transition:
    background-color 0.35s ease,
    border-color 0.35s ease;

  &:hover {
    background-color: var(--wabi-surface-hover);
    border-bottom-color: var(--color-border-hover);

    .title-text {
      background-size: 100% 1px;
    }

    .category-dot {
      opacity: 0.95;
      transform: scale(1.18);
    }

    .card-date {
      color: var(--color-heading);
    }
  }
}

.card-meta {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
  margin-bottom: 0.9rem;
  font-size: 0.76rem;
  letter-spacing: 0.04em;
  color: var(--wabi-ink-muted);
}

.meta-left {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  min-width: 0;
}

.card-index {
  font-family: var(--wabi-mono);
  font-size: 0.72rem;
  opacity: 0.55;
}

.category-dot {
  width: 5px;
  height: 5px;
  border-radius: 50%;
  background-color: var(--tone);
  opacity: 0.72;
  flex-shrink: 0;
  transition:
    opacity 0.3s ease,
    transform 0.3s ease;
}

.category-name {
  color: var(--color-text);
  opacity: 0.78;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.card-date {
  font-family: var(--wabi-mono);
  font-size: 0.74rem;
  font-variant-numeric: tabular-nums;
  letter-spacing: 0.02em;
  flex-shrink: 0;
  transition: color 0.3s ease;
}

.card-title {
  margin: 0 0 0.7rem;
  font-family: var(--wabi-serif);
  font-size: 1.14rem;
  font-weight: 500;
  line-height: 1.5;
  letter-spacing: 0.015em;
  color: var(--color-heading);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.title-text {
  background-image: linear-gradient(currentColor, currentColor);
  background-position: 0 100%;
  background-repeat: no-repeat;
  background-size: 0% 1px;
  padding-bottom: 2px;
  transition: background-size 0.38s cubic-bezier(0.22, 1, 0.36, 1);
}

.card-desc {
  margin: 0;
  font-size: 0.875rem;
  line-height: 1.78;
  color: var(--vt-c-text-light-2);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;

  @media (prefers-color-scheme: dark) {
    color: var(--vt-c-text-dark-2);
    opacity: 0.76;
  }

  &.is-empty {
    opacity: 0.45;
    font-style: italic;
  }
}
</style>
