<script setup lang="ts">
import { noteMap } from 'virtual:note-config';
import { computed, nextTick, ref } from 'vue';
import { useRouter } from 'vue-router';

interface NoteItem {
  path: string;
  category: string;
  meta: {
    title?: string;
    desc?: string;
    date?: string;
    SpecTag?: string;
  };
  date?: string;
}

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

const allNotes = computed<NoteItem[]>(() => {
  return Object.entries(noteMap).flatMap(([category, notes]) =>
    notes.map((note) => ({
      ...note,
      category,
      date: note.meta.date,
    }))
  );
});

const allNotesInDateOrder = computed(() => {
  return [...allNotes.value].sort((a, b) => {
    const dateA = new Date(a.date || '1970-01-01').getTime();
    const dateB = new Date(b.date || '1970-01-01').getTime();
    return dateB - dateA;
  });
});

const latestNote = computed(() => allNotesInDateOrder.value[0]);

const categories = computed(() => ['All', ...Object.keys(noteMap)]);
const currentFilter = ref('All');

const categoryCounts = computed<Record<string, number>>(() => {
  const counts: Record<string, number> = { All: allNotes.value.length };
  for (const [cat, notes] of Object.entries(noteMap)) {
    counts[cat] = notes.length;
  }
  return counts;
});

const visibleNotes = computed(() => {
  if (currentFilter.value === 'All') {
    return allNotesInDateOrder.value.slice(1);
  }
  return allNotesInDateOrder.value.filter((n) => n.category === currentFilter.value);
});

const groupedByYear = computed(() => {
  const groups: { year: string; notes: NoteItem[] }[] = [];
  const map = new Map<string, NoteItem[]>();
  for (const note of visibleNotes.value) {
    const year = getYear(note.meta.date);
    if (!map.has(year)) {
      const list: NoteItem[] = [];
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

const router = useRouter();

function openNote(note: NoteItem) {
  router.push(`/note/${note.path}`);
}
</script>

<template>
  <Teleport to="#filter-teleport-target">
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
  </Teleport>

  <section class="index-stream" ref="listRef">
    <!-- 顶部静谧导读（无硬框，Paco 式斜体衬线点缀） -->
    <article
      v-if="currentFilter === 'All' && latestNote"
      class="lead-block"
      @click="openNote(latestNote)"
    >
      <div class="lead-kicker">
        <span class="kicker-italic">Latest</span>
        <span class="kicker-sep">/</span>
        <span class="kicker-tag">{{ latestNote.meta.SpecTag || latestNote.category }}</span>
        <span class="kicker-sep">·</span>
        <time v-if="latestNote.meta.date" class="kicker-date">
          {{ formatFullDate(latestNote.meta.date) }}
        </time>
      </div>

      <h2 class="lead-title">{{ latestNote.meta.title || latestNote.path }}</h2>
      <p class="lead-excerpt">
        {{ cleanExcerpt(latestNote.meta.desc) || '暂无摘要' }}
      </p>
    </article>

    <!-- Antfu × Paco 式无框年份归档流（悬停高亮当前行、轻柔压淡邻行） -->
    <div class="year-sections">
      <section
        v-for="group in groupedByYear"
        :key="group.year"
        class="year-group"
      >
        <div class="year-watermark" aria-hidden="true">{{ group.year }}</div>

        <ul class="entry-list">
          <li
            v-for="note in group.notes"
            :key="note.path"
            class="entry-item"
            @click="openNote(note)"
          >
            <div class="entry-main">
              <span class="entry-title">{{ note.meta.title || note.path }}</span>
              <span class="entry-meta">
                <span class="entry-tag">{{ note.meta.SpecTag || note.category }}</span>
                <time v-if="note.meta.date" class="entry-date">
                  {{ formatShortDate(note.meta.date) }}
                </time>
              </span>
            </div>
            <p v-if="cleanExcerpt(note.meta.desc)" class="entry-desc">
              {{ cleanExcerpt(note.meta.desc) }}
            </p>
          </li>
        </ul>
      </section>
    </div>
  </section>
</template>

<style lang="scss" scoped>
/* --- 吸顶筛选栏（位于 Banner 之上，保持冷淡透明） --- */
.filter-bar {
  display: flex;
  justify-content: safe center;
  align-items: center;
  gap: 0.3rem;
  padding: 10px 0.75rem;
  overflow-x: auto;
  scrollbar-width: none;
  -webkit-overflow-scrolling: touch;

  &::-webkit-scrollbar {
    display: none;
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
  color: rgba(255, 255, 255, 0.58);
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
  opacity: 0.42;
}

/* --- 主目录流 --- */
.index-stream {
  width: 100%;
}

/* --- 首篇无框柔雾导读 --- */
.lead-block {
  padding: 1.5rem 1.5rem 1.65rem;
  margin: 0 -1.5rem 4rem;
  border-radius: 10px;
  background-color: var(--color-background-soft);
  cursor: pointer;
  transition: background-color 0.25s ease;

  &:hover {
    background-color: var(--color-background-mute);

    .lead-title {
      opacity: 1;
    }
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

/* --- 年份大水印 + 极简无框目录（antfu.me × paco.me） --- */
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

  /* 悬停某一行时轻柔压淡邻行（paco.me 经典细腻质感） */
  &:hover .entry-item {
    opacity: 0.42;
  }

  .entry-item:hover {
    opacity: 1;
  }
}

.entry-item {
  padding: 0.85rem 1rem;
  margin: 0 -1rem;
  border-radius: 8px;
  cursor: pointer;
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
