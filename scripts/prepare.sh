#!/usr/bin/env bash
# يختار ملف الزيب، يفكه، ويقرأ المدخلات
set -euo pipefail
out() { echo "$1=$2" >> "$GITHUB_OUTPUT"; }
env_out() { echo "$1=$2" >> "$GITHUB_ENV"; }

zip=""
# أحدث زيب أضيف أو عُدل في input/
while IFS= read -r f; do
  if [[ "${f,,}" == *.zip && -f "$f" ]]; then zip="$f"; break; fi
done < <(git -c core.quotePath=false log --name-only --format= -- input/)

if [ -z "$zip" ]; then
  echo "::notice::لا يوجد ملف zip داخل input/ ، لا شيء للبناء"
  out has_zip false; exit 0
fi
out has_zip true

# الإعدادات: input/config.txt ثم خانات التشغيل اليدوي
cfg() {
  [ -f input/config.txt ] || return 0
  { grep -E "^$1=" input/config.txt || true; } | tail -1 | cut -d= -f2- | tr -d '\r'
}
one() { printf '%s' "$1" | tr -d '\r\n'; }
bt=$(one "${IN_BUILD_TYPE:-$(cfg build_type)}"); [ "$bt" = release ] || bt=debug
an=$(one "${IN_APP_NAME:-$(cfg app_name)}")
vn=$(one "${IN_VERSION_NAME:-$(cfg version_name)}")
vc=$(one "${IN_VERSION_CODE:-$(cfg version_code)}")
out build_type "$bt"
env_out BUILD_TYPE "$bt"; env_out APP_NAME "$an"; env_out VERSION_NAME "$vn"; env_out VERSION_CODE "$vc"
if [ -f input/icon.png ]; then env_out ICON "$PWD/input/icon.png"; fi

work="$RUNNER_TEMP/src"; mkdir -p "$work"
unzip -q -o "$zip" -d "$work" -x '__MACOSX/*' || [ $? -le 11 ]
res=$(python3 -I scripts/detect.py "$work")
type="${res%%|*}"; root="${res#*|}"
echo "الملف: $zip"
echo "النوع: $type"
if [ "$type" = unknown ]; then
  echo "::error::لم أعرف نوع المشروع: لا يوجد pubspec.yaml ولا package.json ولا ملفات Gradle ولا index.html"
  exit 1
fi
out type "$type"
env_out PROJECT_TYPE "$type"; env_out PROJECT_DIR "$root"
