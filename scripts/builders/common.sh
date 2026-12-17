npm_install() {
  local flags=()
  [ -e "$STATE/npm_legacy" ] && flags+=(--legacy-peer-deps)
  if [ -f pnpm-lock.yaml ]; then npx -y pnpm@10 install --no-frozen-lockfile --config.node-linker=hoisted
  elif [ -f yarn.lock ]; then npx -y yarn@1 install
  else npm install "${flags[@]}"; fi
}

customize() { # $1 = مجلد android
  local main
  main=$(find "$1" -path '*/src/main/AndroidManifest.xml' -not -path '*/node_modules/*' -not -path '*/build/*' | sort | { grep -m1 '/app/src/main/' || true; })
  [ -n "$main" ] || return 0
  local dir; dir=$(dirname "$main")
  python3 -I - "$dir" <<'PY'
import os, re, shutil, sys
from xml.sax.saxutils import escape
d = sys.argv[1]; man = os.path.join(d, "AndroidManifest.xml")
m = open(man, encoding="utf-8").read()
def attr(name, val):
    global m
    a = f'android:{name}="{val}"'
    if re.search(rf'android:{name}="[^"]*"', m.split("<application",1)[1].split(">",1)[0]):
        h, t = m.split("<application", 1)
        m = h + "<application" + re.sub(rf'android:{name}="[^"]*"', lambda _: a, t, count=1)
    else:
        m = m.replace("<application", "<application " + a, 1)
n = os.environ.get("APP_NAME")
if n:
    v = escape(n, {'"': "&quot;"}).replace("'", "\\'")
    s = os.path.join(d, "res/values/strings.xml")
    t = open(s, encoding="utf-8").read() if os.path.exists(s) else ""
    pat = r'(<string name="app_name"[^>]*>).*?(</string>)'
    if re.search(pat, t):
        open(s, "w", encoding="utf-8").write(re.sub(pat, lambda x: x[1] + v + x[2], t))
        attr("label", "@string/app_name")
    else:
        attr("label", escape(n, {'"': "&quot;"}))
icon = os.environ.get("ICON")
if icon:
    os.makedirs(os.path.join(d, "res/drawable-nodpi"), exist_ok=True)
    shutil.copy(icon, os.path.join(d, "res/drawable-nodpi/custom_app_icon.png"))
    attr("icon", "@drawable/custom_app_icon"); attr("roundIcon", "@drawable/custom_app_icon")
open(man, "w", encoding="utf-8").write(m)
PY
  local g
  for g in "$dir/../../build.gradle" "$dir/../../build.gradle.kts"; do
    [ -f "$g" ] || continue
    if [[ "${VERSION_CODE:-}" =~ ^[0-9]+$ ]]; then sed -i -E "s/(versionCode[ =]+).*/\1$VERSION_CODE/" "$g"; fi
    if [[ "${VERSION_NAME:-}" =~ ^[0-9A-Za-z._-]+$ ]]; then sed -i -E "s/(versionName[ =]+).*/\1\"$VERSION_NAME\"/" "$g"; fi
  done
}

gradle_build() { # $1 = مجلد فيه settings.gradle أو build.gradle
  ( cd "$1"
    echo "sdk.dir=$ANDROID_HOME" > local.properties
    local cmd=gradle
    if [ -f "$STATE/gradle_version" ]; then
      v=$(cat "$STATE/gradle_version")
      [ -x "$STATE/gradle-$v/bin/gradle" ] || { curl -fsSLo "$STATE/g.zip" "https://services.gradle.org/distributions/gradle-$v-bin.zip"; unzip -q "$STATE/g.zip" -d "$STATE"; }
      cmd="$STATE/gradle-$v/bin/gradle"
    elif [ -f gradlew ] && [ -f gradle/wrapper/gradle-wrapper.jar ] && [ ! -e "$STATE/system_gradle" ]; then
      sed -i 's/\r$//' gradlew; cmd="bash ./gradlew"
    fi
    local extra=()
    [ -e "$STATE/no_lint" ] && extra+=(-x lint -x lintVitalRelease -x lintVitalAnalyzeRelease -x lintVitalReportRelease)
    local task=assembleDebug; [ "$BUILD_TYPE" = release ] && task=assembleRelease
    $cmd --no-daemon --stacktrace "$task" "${extra[@]}"
  )
}
