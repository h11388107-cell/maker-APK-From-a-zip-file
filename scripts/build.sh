#!/usr/bin/env bash
# يبني، وعند الفشل يجرب إصلاحا ويعيد. يتوقف عندما لا يبقى حل.
set -uo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
export REPORT="$PWD/report" OUT="$PWD/out" STATE="$RUNNER_TEMP/state"
mkdir -p "$REPORT" "$OUT" "$STATE"
export JAVA_HOME="${JAVA_HOME_17_X64:-$JAVA_HOME}"
echo "$JAVA_HOME" > "$STATE/java_home"
R="$REPORT/report.md"
printf '# تقرير البناء\n\n- النوع: %s\n- النسخة: %s\n\n' "$PROJECT_TYPE" "$BUILD_TYPE" > "$R"

finish() { cat "$R" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"; exit "$1"; }

for n in $(seq 1 15); do
  log="$REPORT/attempt-$n.log"
  echo "::group::المحاولة $n"
  export JAVA_HOME="$(cat "$STATE/java_home")"
  touch "$STATE/start"
  bash "$HERE/builders/run.sh" 2>&1 | tee "$log"
  code=${PIPESTATUS[0]}
  echo "::endgroup::"
  if [ "$code" -eq 0 ]; then
    i=0
    while IFS= read -r -d '' apk; do
      i=$((i+1)); cp "$apk" "$OUT/app-$BUILD_TYPE-$i.apk"
    done < <(find "$PROJECT_DIR" -path '*/outputs/*' -name '*.apk' ! -name '*androidTest*' -newer "$STATE/start" -not -path '*/node_modules/*' -print0)
    if [ "$i" -gt 0 ]; then
      echo "✅ نجح في المحاولة $n، عدد ملفات APK: $i" >> "$R"; finish 0
    fi
    echo "❌ انتهى البناء دون ملف APK. قد يكون المشروع مكتبة وليس تطبيقا." >> "$R"; finish 1
  fi
  echo "::warning title=المحاولة $n::$({ grep -m1 -A25 "What went wrong" "$log" || tail -n 25 "$log"; } | sed "s/%/%25/g" | awk '{printf "%s%%0A", $0}')"
  fix=$(bash "$HERE/fix.sh" "$log")
  if [ -z "$fix" ]; then
    { echo "❌ توقف بعد المحاولة $n: لا يوجد حل آخر أجربه."; echo; echo "آخر الخطأ:"; echo '```'
      tail -n 60 "$log"; echo '```'; } >> "$R"
    finish 1
  fi
  echo "- المحاولة $n فشلت، الحل المجرب: $fix" >> "$R"
done
echo "❌ توقف بعد 15 محاولة." >> "$R"; finish 1
