<script lang="ts" setup>
import Tab from 'primevue/tab';
import TabList from 'primevue/tablist';
import Tabs from 'primevue/tabs';

import { tabConfig } from '@/config/tabs';
import Styles from './NavBar.module.scss';
import { computed } from 'vue';
import { useRoute, useRouter } from 'vue-router';

const router = useRouter();
const route = useRoute();
const isHome = computed(() => route.path === '/');
</script>

<template>
  <div :class="[Styles.navbar, !isHome && Styles.navbarSurface]">
    <Tabs :value="route.path">
      <TabList>
        <Tab
          v-for="tab in tabConfig"
          :key="tab.title"
          :value="tab.url"
          @click="router.push(tab.url)"
        >
          {{ tab.title }}
        </Tab>
      </TabList>
    </Tabs>
  </div>
</template>
