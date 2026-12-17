export JAVA_HOME="${JAVA_HOME_21_X64:-$JAVA_HOME}"
npm_install
if node -e 'process.exit(require("./package.json").scripts?.build?0:1)'; then npm run build; fi
dir=""
for c in dist build out www public .; do
  [ -f "$c/index.html" ] && { dir=$c; break; }
done
if [ -z "$dir" ]; then
  f=$(find dist build -name index.html 2>/dev/null | head -1); [ -n "$f" ] && dir=$(dirname "$f")
fi
[ -n "$dir" ] || { echo "لم أجد index.html بعد بناء الموقع"; exit 1; }
if [ -d android ] && ls capacitor.config.* >/dev/null 2>&1; then
  npx cap sync android
  customize android; gradle_build android
else
  source "$B/capacitor.sh"; wrap "$dir"
fi
