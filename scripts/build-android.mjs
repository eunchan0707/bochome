// `npm run build:android` 도우미: Windows / macOS / Linux 모두에서
// android/ 폴더의 Gradle Wrapper를 찾아 디버그 APK(assembleDebug)를 빌드합니다.
// 결과물: android/app/build/outputs/apk/debug/app-debug.apk
import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const androidDir = join(root, 'android');

if (!existsSync(androidDir)) {
  console.error('[build:android] android 폴더가 없습니다. 먼저 `npx cap add android` 를 실행하세요.');
  process.exit(1);
}

const isWindows = process.platform === 'win32';
const gradlew = join(androidDir, isWindows ? 'gradlew.bat' : 'gradlew');

const result = spawnSync(gradlew, ['assembleDebug'], {
  cwd: androidDir,
  stdio: 'inherit',
  shell: isWindows,
});

if (result.error) {
  console.error('[build:android] Gradle 실행 실패:', result.error.message);
  if (!isWindows) {
    console.error('macOS/Linux에서는 `chmod +x android/gradlew` 후 다시 시도해 보세요.');
  }
  process.exit(1);
}

process.exit(result.status ?? 1);
