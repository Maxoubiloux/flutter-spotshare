import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: ['*.rules.test.ts'],
    // The files share one emulator, emptied before each test: running them
    // at the same time would mix their data.
    fileParallelism: false,
    testTimeout: 15000,
    hookTimeout: 30000,
  },
});
