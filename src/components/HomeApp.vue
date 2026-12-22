<script setup lang="ts">
import { ref, computed, onMounted, onUnmounted, nextTick } from 'vue';
import { serverConfig } from '@/config/server';

export interface HomeNoteItem {
  path: string;
  folder: string;
  fileName: string;
  meta: {
    title: string;
    desc: string;
    date: string;
    SpecTag?: string;
  };
}

const props = defineProps<{
  notes: HomeNoteItem[];
}>();

// --- Sticky Banner 物理缩放状态 ---
const MIN_HEIGHT = 52.5;
const viewportHeight = ref(900);
const scrollY = ref(0);

const updateState = () => {
  scrollY.value = window.scrollY;
};

const updateViewport = () => {
  viewportHeight.value = window.innerHeight;
  updateState();
};

onMounted(() => {
  updateViewport();
  window.addEventListener('scroll', updateState, { passive: true });
  window.addEventListener('resize', updateViewport, { passive: true });
});

onUnmounted(() => {
  window.removeEventListener('scroll', updateState);
  window.removeEventListener('resize', updateViewport);
});

const progress = computed(() => {
  const denom = Math.max(1, viewportHeight.value - MIN_HEIGHT);
  return Math.min(Math.max(scrollY.value / denom, 0), 1);
});

const bannerHeight = computed(() => {
  const h = viewportHeight.value - scrollY.value;
  return `${Math.max(MIN_HEIGHT, h)}px`;
});

const overlayOpacity = computed(() => 0.3 + 0.6 * progress.value);
const titleScale = computed(() => 1 - 0.6 * progress.value);
const titlePadding = computed(() => `${40 - 30 * progress.value}px`);

// --- 笔记索引与筛选逻辑 ---
function cleanExcerpt(text?: string) {
  if (!text) return '';
  return text
    .replace(/!\[\[[^\]]+\]\]/g, '')
    .replace(/\[![a-zA-Z]+\]\s*/g, '')
    .replace(/<[^>]+>/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

function getYear(date?: string) {
  if (!date) return 'Archive';
  const match = date.match(/^(\d{4})/);
  return match ? match[1] : 'Archive';
}

function formatShortDate(date?: string) {
  if (!date) return '';
  const parts = date.split(/[/-]/);
  if (parts.length >= 3) {
    return `${parts[1].padStart(2, '0')}.${parts[2].padStart(2, '0')}`;
  }
  return date.replace(/\//g, '.');
}

function formatFullDate(date?: string) {
  return date ? date.replace(/\//g, '.') : '';
}

function noteHref(note: HomeNoteItem) {
  return `/note/${encodeURIComponent(note.folder)}/${encodeURIComponent(note.fileName)}/`;
}

const categories = computed(() => {
  const set = new Set<string>();
  for (const n of props.notes) set.add(n.folder);
  return ['All', ...Array.from(set)];
});

const categoryCounts = computed<Record<string, number>>(() => {
  const counts: Record<string, number> = { All: props.notes.length };
  for (const n of props.notes) {
    counts[n.folder] = (counts[n.folder] || 0) + 1;
  }
  return counts;
});

const currentFilter = ref('All');
const latestNote = computed(() => props.notes[0]);

const visibleNotes = computed(() => {
  if (currentFilter.value === 'All') {
    return props.notes.slice(1);
  }
  return props.notes.filter((n) => n.folder === currentFilter.value);
});

const groupedByYear = computed(() => {
  const groups: { year: string; notes: HomeNoteItem[] }[] = [];
  const map = new Map<string, HomeNoteItem[]>();
  for (const note of visibleNotes.value) {
    const year = getYear(note.meta.date);
    if (!map.has(year)) {
      const list: HomeNoteItem[] = [];
      map.set(year, list);
      groups.push({ year, notes: list });
    }
    map.get(year)!.push(note);
  }
  return groups;
});

const listRef = ref<HTMLElement | null>(null);

function setFilter(cat: string) {
  currentFilter.value = cat;
  nextTick(() => {
    if (listRef.value) {
      const rect = listRef.value.getBoundingClientRect();
      const absoluteTop = rect.top + window.scrollY;
      window.scrollTo({
        top: Math.max(0, absoluteTop - 110),
        behavior: 'smooth',
      });
    }
  });
}
</script>

<template>
  <div class="home-shell">
    <!-- 占满首屏的 Banner 占位区 -->
    <div class="banner-spacer"></div>

    <!-- 吸顶收缩 Banner -->
    <div class="sticky-banner" :style="{ height: bannerHeight }">
      <img src="/assets/banner.jpg" alt="Rin'z Lab banner" class="banner-img" />
      <div
        class="banner-overlay"
        :style="{ backgroundColor: `rgba(0, 0, 0, ${overlayOpacity})` }"
      ></div>

      <div
        class="banner-title"
        :style="{
          transform: `scale(${titleScale})`,
          paddingBottom: titlePadding,
          paddingRight: '60px',
        }"
      >
        <span>{{ serverConfig.name }}</span>
      </div>

      <!-- 紧贴 Banner 底部的吸顶筛选栏（随 Banner 收缩自然居中嵌进 52.5px 顶栏） -->
      <nav class="filter-bar" aria-label="笔记分类筛选">
        <button
          v-for="cat in categories"
          :key="cat"
          type="button"
          class="filter-tab"
          :class="{ active: currentFilter === cat }"
          @click="setFilter(cat)"
        >
          <span>{{ cat === 'All' ? '全部' : cat }}</span>
          <span class="tab-count">{{ categoryCounts[cat] ?? 0 }}</span>
        </button>
      </nav>
    </div>

    <!-- 主内容区：Antfu × Paco 无硬框极简目录 -->
    <div class="content">
      <section class="index-stream" ref="listRef">
        <a
          v-if="currentFilter === 'All' && latestNote"
          :href="noteHref(latestNote)"
          class="lead-block"
        >
          <div class="lead-kicker">
            <span class="kicker-italic">Latest</span>
            <span class="kicker-sep">/</span>
            <span class="kicker-tag">{{ latestNote.meta.SpecTag || latestNote.folder }}</span>
            <span class="kicker-sep">·</span>
            <time v-if="latestNote.meta.date" class="kicker-date">
              {{ formatFullDate(latestNote.meta.date) }}
            </time>
          </div>
          <h2 class="lead-title">{{ latestNote.meta.title }}</h2>
          <p class="lead-excerpt">
            {{ cleanExcerpt(latestNote.meta.desc) || '暂无摘要' }}
          </p>
        </a>

        <div class="year-sections">
          <section
            v-for="group in groupedByYear"
            :key="group.year"
            class="year-group"
          >
            <div class="year-watermark" aria-hidden="true">{{ group.year }}</div>

            <ul class="entry-list">
              <li v-for="note in group.notes" :key="note.path" class="entry-row">
                <a :href="noteHref(note)" class="entry-item">
                  <div class="entry-main">
                    <span class="entry-title">{{ note.meta.title }}</span>
                    <span class="entry-meta">
                      <span class="entry-tag">{{ note.meta.SpecTag || note.folder }}</span>
                      <time v-if="note.meta.date" class="entry-date">
                        {{ formatShortDate(note.meta.date) }}
                      </time>
                    </span>
                  </div>
                  <p v-if="cleanExcerpt(note.meta.desc)" class="entry-desc">
                    {{ cleanExcerpt(note.meta.desc) }}
                  </p>
                </a>
              </li>
            </ul>
          </section>
        </div>
      </section>
    </div>
  </div>
</template>

<style lang="scss" scoped>
.banner-spacer {
  height: 100vh;
  width: 100%;
}

.sticky-banner {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100vh;
  overflow: hidden;
  z-index: 1000;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.16);
  will-change: height;
}

.banner-img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  object-position: center top;
  display: block;
}

.banner-overlay {
  position: absolute;
  inset: 0;
  transition: background-color 0.1s linear;
  pointer-events: none;
}

.banner-title {
  position: absolute;
  bottom: 0;
  right: 0;
  width: 100%;
  display: flex;
  justify-content: flex-end;
  align-items: flex-end;
  font-size: 58px;
  color: white;
  font-family: ubuntu, system-ui, sans-serif;
  font-weight: 600;
  transform-origin: right bottom;
  will-change: transform, padding-bottom;
  white-space: nowrap;
  user-select: none;
  pointer-events: none;
}

/* 筛选栏位于 Banner 底部，与收缩后的 52.5px 顶栏完美同高 */
.filter-bar {
  position: absolute;
  bottom: 0;
  left: 50%;
  transform: translateX(-50%);
  width: min(76%, 900px);
  height: 52.5px;
  display: flex;
  justify-content: safe center;
  align-items: center;
  gap: 0.25rem;
  padding: 0 0.75rem;
  overflow-x: auto;
  scrollbar-width: none;
  -webkit-overflow-scrolling: touch;
  z-index: 1003;

  &::-webkit-scrollbar {
    display: none;
  }

  @media (max-width: 900px) {
    width: 100%;
    padding: 0 0.75rem;
  }
}

.filter-tab {
  position: relative;
  display: inline-flex;
  align-items: baseline;
  gap: 0.3rem;
  padding: 0.38rem 0.72rem;
  border: none;
  background: transparent;
  color: rgba(255, 255, 255, 0.6);
  font-family: inherit;
  font-size: 0.82rem;
  letter-spacing: 0.02em;
  white-space: nowrap;
  cursor: pointer;
  transition: color 0.2s ease;

  &::after {
    content: '';
    position: absolute;
    left: 0.72rem;
    right: 0.72rem;
    bottom: 2px;
    height: 1px;
    background: rgba(255, 255, 255, 0.9);
    transform: scaleX(0);
    transition: transform 0.28s cubic-bezier(0.22, 1, 0.36, 1);
  }

  &:hover {
    color: rgba(255, 255, 255, 0.92);
  }

  &.active {
    color: #ffffff;
    font-weight: 500;

    &::after {
      transform: scaleX(1);
    }

    .tab-count {
      opacity: 0.75;
    }
  }
}

.tab-count {
  font-family: var(--wabi-mono);
  font-size: 0.68rem;
  opacity: 0.44;
}

.content {
  max-width: 760px;
  margin: 0 auto;
  position: relative;
  z-index: 2;
  background-color: var(--color-background);
  min-height: 100vh;
  padding: 4rem 1.75rem 6rem;

  @media (max-width: 640px) {
    padding: 2.5rem 1.25rem 4rem;
  }
}

.index-stream {
  width: 100%;
}

.lead-block {
  display: block;
  padding: 1.5rem 1.5rem 1.65rem;
  margin: 0 -1.5rem 4rem;
  border-radius: 10px;
  background-color: var(--color-background-soft);
  text-decoration: none;
  color: inherit;
  transition: background-color 0.25s ease;

  &:hover {
    background-color: var(--color-background-mute);
  }

  @media (max-width: 640px) {
    margin: 0 -0.75rem 3rem;
    padding: 1.25rem;
  }
}

.lead-kicker {
  display: flex;
  align-items: baseline;
  flex-wrap: wrap;
  gap: 0.45rem;
  margin-bottom: 0.65rem;
  font-size: 0.78rem;
  color: var(--wabi-ink-muted);
}

.kicker-italic {
  font-family: var(--wabi-serif);
  font-style: italic;
  font-size: 0.92rem;
  color: var(--color-heading);
}

.kicker-sep {
  opacity: 0.4;
}

.kicker-date {
  font-family: var(--wabi-mono);
  font-size: 0.74rem;
  font-variant-numeric: tabular-nums;
}

.lead-title {
  margin: 0 0 0.55rem;
  font-size: 1.38rem;
  font-weight: 600;
  line-height: 1.4;
  letter-spacing: -0.02em;
  color: var(--color-heading);

  @media (max-width: 640px) {
    font-size: 1.2rem;
  }
}

.lead-excerpt {
  margin: 0;
  font-size: 0.9rem;
  line-height: 1.75;
  color: var(--vt-c-text-light-2);
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;

  @media (prefers-color-scheme: dark) {
    color: var(--vt-c-text-dark-2);
  }
}

.year-sections {
  display: flex;
  flex-direction: column;
  gap: 3.5rem;
}

.year-group {
  position: relative;
}

.year-watermark {
  position: relative;
  margin-bottom: 0.75rem;
  font-family: var(--wabi-mono);
  font-size: 3.25rem;
  font-weight: 700;
  line-height: 1;
  letter-spacing: -0.04em;
  color: var(--wabi-ink-faint);
  user-select: none;
  pointer-events: none;

  @media (max-width: 640px) {
    font-size: 2.4rem;
  }
}

.entry-list {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.2rem;

  &:hover .entry-item {
    opacity: 0.42;
  }

  .entry-item:hover {
    opacity: 1;
  }
}

.entry-row {
  margin: 0;
  padding: 0;
}

.entry-item {
  display: block;
  padding: 0.85rem 1rem;
  margin: 0 -1rem;
  border-radius: 8px;
  text-decoration: none;
  color: inherit;
  transition:
    opacity 0.25s ease,
    background-color 0.22s ease;

  &:hover {
    background-color: var(--wabi-surface-hover);
  }

  @media (max-width: 640px) {
    padding: 0.8rem 0.65rem;
    margin: 0 -0.65rem;
  }
}

.entry-main {
  display: flex;
  align-items: baseline;
  justify-content: space-between;
  gap: 1.25rem;

  @media (max-width: 600px) {
    flex-direction: column;
    gap: 0.25rem;
  }
}

.entry-title {
  font-size: 1rem;
  font-weight: 500;
  line-height: 1.5;
  letter-spacing: -0.01em;
  color: var(--color-heading);
}

.entry-meta {
  display: inline-flex;
  align-items: baseline;
  gap: 0.75rem;
  flex-shrink: 0;
  font-size: 0.78rem;
  color: var(--wabi-ink-muted);
}

.entry-tag {
  font-size: 0.74rem;
  opacity: 0.75;
}

.entry-date {
  font-family: var(--wabi-mono);
  font-size: 0.76rem;
  font-variant-numeric: tabular-nums;
}

.entry-desc {
  margin: 0.3rem 0 0;
  font-size: 0.855rem;
  line-height: 1.65;
  color: var(--wabi-ink-muted);
  display: -webkit-box;
  -webkit-line-clamp: 1;
  -webkit-box-orient: vertical;
  overflow: hidden;
}
</style>
