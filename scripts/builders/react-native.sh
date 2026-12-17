npm_install
if [ ! -d android ]; then echo "مشروع React Native بلا مجلد android"; exit 1; fi
customize android
gradle_build android
