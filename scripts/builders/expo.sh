npm_install
[ -d android ] || CI=1 npx expo prebuild --platform android --no-install
customize android
gradle_build android
