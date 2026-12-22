<script setup lang="ts">
import { serverConfig } from '@/config/server';
</script>

<template>
  <div class="footer">
    <div>
      2024 - 2026 {{ serverConfig.name }}.
    </div>
    <div>
      {{ serverConfig.slogan }}
    </div>
  </div>
</template>

<style lang="scss" scoped>
.footer {
  width: 100%;
  max-width: 760px;
  margin: 0 auto;
  padding: 2.25rem 1.75rem 3.75rem;
  border-top: 1px solid var(--color-border);
  font-size: 0.78rem;
  color: var(--wabi-ink-muted);
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 0.3rem;

  div {
    width: fit-content;
    margin: 0 auto;
  }
}
</style>
