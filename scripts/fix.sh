#!/usr/bin/env bash
# يقرأ سجل الخطأ ويطبق أول حل مناسب لم يجرب. يطبع اسم الحل، أو لا شيء.
log="$1"; cd "$PROJECT_DIR"
has() { grep -qiE "$1" "$log"; }
new() { [ ! -e "$STATE/fix-$1" ] && touch "$STATE/fix-$1"; }
prop() {
  local d
  while IFS= read -r d; do
    touch "$d/gradle.properties"
    sed -i "/^${1//./\\.}=/d" "$d/gradle.properties"
    printf '\n%s=%s\n' "$1" "$2" >> "$d/gradle.properties"
  done < <(find . -name 'settings.gradle*' -not -path '*/node_modules/*' -printf '%h\n')
}
gradles() { find . \( -name build.gradle -o -name build.gradle.kts \) -not -path '*/node_modules/*' "$@"; }

if has 'requires Java 21|invalid source release: 21|compatible with Java 21|languageVersion=21' && new jdk21; then
  echo "${JAVA_HOME_21_X64}" > "$STATE/java_home"; echo "استعمال Java 21"; exit; fi
if has 'Unsupported class file major version|invalid source release|requires Java 17|Incompatible.*Java' && new jdk-switch; then
  echo "${JAVA_HOME_21_X64}" > "$STATE/java_home"; echo "تغيير إصدار Java إلى 21"; exit; fi
if has 'OutOfMemoryError|Java heap space|Metaspace|daemon disappeared' && new memory; then
  prop org.gradle.jvmargs '-Xmx5g -XX:MaxMetaspaceSize=1g'; echo "زيادة ذاكرة Gradle"; exit; fi
if has 'android.useAndroidX|AndroidX dependencies' && new androidx; then
  prop android.useAndroidX true; prop android.enableJetifier true; echo "تفعيل AndroidX"; exit; fi
if has 'google-services.json is missing|File google-services.json' && new gms; then
  gradles -exec sed -i -E '/com\.google\.gms\.google-services|libs\.plugins\.google\.services|com\.google\.firebase\.crashlytics/d' {} +
  echo "تعطيل إضافة Google Services لأن ملفها ناقص"; exit; fi
if has 'keystore.*(not found|does not exist)|validateSigning' && new keystore; then
  gradles -exec sed -i -E '/signingConfig[ =]/d' {} +
  echo "إزالة إعداد توقيع يشير إلى مفتاح ناقص"; exit; fi
if has 'compile against version [0-9]+' && new compilesdk; then
  v=$(grep -oiE 'compile against version [0-9]+' "$log" | grep -oE '[0-9]+$' | sort -n | tail -1)
  gradles -exec sed -i -E "s/(compileSdk(Version)?[ =(]+)[0-9]+/\1$v/" {} +
  echo "رفع compileSdk إلى $v"; exit; fi
if has 'Minimum supported Gradle version|requires Gradle' && new gradle-version; then
  v=$(grep -oiE '(Minimum supported Gradle version is|requires Gradle) [0-9]+(\.[0-9]+)+' "$log" | grep -oE '[0-9]+(\.[0-9]+)+' | sort -V | tail -1)
  if [ -n "$v" ]; then echo "$v" > "$STATE/gradle_version"; echo "تنزيل Gradle $v"; exit; fi; fi
if has 'gradle-wrapper|GradleWrapperMain|gradlew.*(not found|No such)' && new system-gradle; then
  touch "$STATE/system_gradle"; echo "استعمال Gradle الخاص بالخادم بدل wrapper التالف"; exit; fi
if has 'lint.*(found errors|failed)|lintVital' && new lint; then
  touch "$STATE/no_lint"; echo "تخطي فحص Lint"; exit; fi
if has 'ERESOLVE|peer dep' && new npm-peer; then
  touch "$STATE/npm_legacy"; echo "تثبيت المكتبات مع legacy-peer-deps"; exit; fi
if has 'npm ERR|npm error' && new npm-clean; then
  find . -name package-lock.json -maxdepth 1 -delete; rm -rf node_modules; touch "$STATE/npm_legacy"
  echo "حذف package-lock وإعادة تثبيت المكتبات"; exit; fi
if has '\.env' && [ -f .env.example ] && [ ! -f .env ] && new dotenv; then
  cp .env.example .env; echo "إنشاء .env من .env.example"; exit; fi
if has 'Could not (GET|HEAD|download)|timed out|Connection reset|ECONNRESET|ETIMEDOUT' && new network; then
  sleep 30; echo "إعادة المحاولة بعد خطأ في الشبكة"; exit; fi
exit 0
