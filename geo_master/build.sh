export PATH=$PWD/f/bin:$PATH
./f/bin/flutter pub get --enforce-lockfile
./f/bin/flutter create . --platforms web
./f/bin/flutter build web --release --dart-define=NEON_AUTH_URL=$NEON_AUTH_URL --dart-define=NEON_DATA_API_URL=$NEON_DATA_API_URL