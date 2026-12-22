<script setup lang="ts">
defineProps<{
  name: string;
  url: string;
  desc?: string;
  tag?: string;
}>();
</script>

<template>
  <a :href="url" target="_blank" rel="noopener noreferrer" class="mdx-repo">
    <div class="repo-top">
      <span class="repo-name">{{ name }}</span>
      <span class="repo-right">
        <span v-if="tag" class="repo-tag">{{ tag }}</span>
        <span class="repo-arrow" aria-hidden="true">↗</span>
      </span>
    </div>
    <p v-if="desc" class="repo-desc">{{ desc }}</p>
  </a>
</template>

<style lang="scss" scoped>
.mdx-repo {
  display: block;
  margin: 0.65rem 0;
  padding: 0.95rem 1.15rem;
  border-radius: 9px;
  background-color: var(--color-background-soft);
  text-decoration: none;
  color: var(--color-heading);
  transition: background-color 0.2s ease;

  &:hover {
    background-color: var(--color-background-mute);

    .repo-arrow {
      transform: translate(2px, -2px);
      color: var(--color-heading);
    }
  }
}

.repo-top {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 1rem;
}

.repo-name {
  font-family: var(--wabi-mono);
  font-size: 0.88rem;
  font-weight: 500;
  color: var(--color-heading);
}

.repo-right {
  display: inline-flex;
  align-items: center;
  gap: 0.6rem;
  flex-shrink: 0;
}

.repo-tag {
  font-family: var(--wabi-mono);
  font-size: 0.72rem;
  color: var(--wabi-ink-muted);
}

.repo-arrow {
  font-size: 0.85rem;
  color: var(--wabi-ink-muted);
  transition:
    transform 0.2s ease,
    color 0.2s ease;
}

.repo-desc {
  margin: 0.35rem 0 0;
  font-size: 0.84rem;
  line-height: 1.6;
  color: var(--vt-c-text-light-2);

  @media (prefers-color-scheme: dark) {
    color: var(--vt-c-text-dark-2);
  }
}
</style>
