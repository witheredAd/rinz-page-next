<template>
  <div class="mdx-lead">
    <slot />
  </div>
</template>

<style lang="scss" scoped>
.mdx-lead {
  margin: 0 0 2.25rem;
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 1.08rem;
  line-height: 1.85;
  color: var(--vt-c-text-light-2);

  @media (prefers-color-scheme: dark) {
    color: var(--vt-c-text-dark-2);
  }

  :deep(p) {
    margin: 0.65em 0;
  }

  :deep(p:first-child) {
    margin-top: 0;
  }

  :deep(p:last-child) {
    margin-bottom: 0;
  }
}
</style>
