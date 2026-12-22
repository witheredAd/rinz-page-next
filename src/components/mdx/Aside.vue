<script setup lang="ts">
defineProps<{
  label?: string;
}>();
</script>

<template>
  <aside class="mdx-aside">
    <span v-if="label" class="aside-label">{{ label }}</span>
    <div class="aside-body">
      <slot />
    </div>
  </aside>
</template>

<style lang="scss" scoped>
.mdx-aside {
  margin: 1.65rem 0;
  padding: 0.15rem 0 0.15rem 1.15rem;
  border-left: 1.5px solid var(--color-border-hover);
  color: var(--vt-c-text-light-2);
  font-size: 0.9rem;
  line-height: 1.8;

  @media (prefers-color-scheme: dark) {
    color: var(--vt-c-text-dark-2);
  }
}

.aside-label {
  display: inline-block;
  margin-bottom: 0.3rem;
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 0.84rem;
  color: var(--wabi-ink-muted);
}

.aside-body {
  :deep(p) {
    margin: 0.45em 0;
  }

  :deep(p:first-child) {
    margin-top: 0;
  }

  :deep(p:last-child) {
    margin-bottom: 0;
  }
}
</style>
