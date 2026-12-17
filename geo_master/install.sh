# Keep the same version as flutter-version in .github/workflows/dart.yml
git clone --depth 1 -b 3.41.9 https://github.com/flutter/flutter.git f
export PATH=$PWD/f/bin:$PATH
./f/bin/flutter config --enable-web