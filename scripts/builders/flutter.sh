[ -d android ] || flutter create --platforms=android .
flutter pub get
customize android
args=(--"$BUILD_TYPE")
[[ "${VERSION_NAME:-}" =~ ^[0-9A-Za-z._-]+$ ]] && args+=(--build-name "$VERSION_NAME")
[[ "${VERSION_CODE:-}" =~ ^[0-9]+$ ]] && args+=(--build-number "$VERSION_CODE")
flutter build apk "${args[@]}"
