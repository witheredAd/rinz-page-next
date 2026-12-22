<script setup lang="ts">
export interface SpecItem {
  label: string;
  value: string;
}

defineProps<{
  items: SpecItem[];
}>();
</script>

<template>
  <dl class="mdx-specs">
    <div v-for="item in items" :key="item.label" class="spec-cell">
      <dt class="spec-label">{{ item.label }}</dt>
      <dd class="spec-value">{{ item.value }}</dd>
    </div>
  </dl>
</template>

<style lang="scss" scoped>
.mdx-specs {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(135px, 1fr));
  gap: 1rem 1.25rem;
  margin: 1.75rem 0 2.25rem;
  padding: 1.1rem 1.3rem;
  border-radius: 10px;
  background-color: var(--color-background-soft);
}

.spec-cell {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  min-width: 0;
}

.spec-label {
  font-family: var(--wabi-mono);
  font-size: 0.7rem;
  letter-spacing: 0.06em;
  text-transform: uppercase;
  color: var(--wabi-ink-muted);
}

.spec-value {
  margin: 0;
  font-size: 0.88rem;
  font-weight: 500;
  color: var(--color-heading);
  word-break: break-word;
}
</style>
