wrap() { # $1 = مجلد فيه index.html
  local src; src=$(cd "$1" && pwd)
  local w="$PROJECT_DIR/.apk-wrapper"
  rm -rf "$w"; mkdir -p "$w/www"
  tar -C "$src" --exclude=./.apk-wrapper --exclude=./node_modules --exclude=./.git --exclude='./.env*' -cf - . | tar -C "$w/www" -xf -
  ( cd "$w"
    echo '{"name":"apk-wrapper","private":true}' > package.json
    npm install @capacitor/core@7 @capacitor/cli@7 @capacitor/android@7
    echo '{"appId":"com.ziptoapk.app","appName":"App","webDir":"www"}' > capacitor.config.json
    npx cap add android
    APP_NAME="${APP_NAME:-App}" customize android
    gradle_build android )
}
