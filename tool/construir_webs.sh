#!/usr/bin/env bash
# Construye las tres webs, listas para `firebase deploy --only hosting` (ver firebase.json):
#   build/web            https://missalemozarabicum.web.app
#   build/web_mozarabic  https://mozarabic.web.app (lib/config/variante.dart)
#   build/web_admin      https://missalemozarabicum-admin.web.app (lib/main_admin.dart)
# Uso, desde la carpeta de la app: bash tool/construir_webs.sh
set -euo pipefail
cd "$(dirname "$0")/.."
base="$(pwd -W 2>/dev/null || pwd)"
comunes=(--release --no-web-resources-cdn --pwa-strategy=none)

# Los textos de las misas van dentro de las webs: se generan con los últimos datos del importador
# (con TEXTOS_YA=1 ya están puestos: así lo hace la publicación automática de GitHub)
if [ -z "${TEXTOS_YA:-}" ] && [ -f ../src/fase5_subir.js ]; then (cd .. && node src/fase5_subir.js --exportar-web); fi
ls assets/textos/*.json > /dev/null

flutter build web "${comunes[@]}"
flutter build web "${comunes[@]}" --dart-define=VARIANTE=mozarabic -o "$base/build/web_mozarabic"
flutter build web "${comunes[@]}" -t lib/main_admin.dart -o "$base/build/web_admin"

# La administración tiene su propio nombre al instalarla o en la pestaña
sed -i -e 's#<title>.*</title>#<title>Administración · Missale Mozarabicum</title>#' \
  -e 's#\(apple-mobile-web-app-title" content="\)[^"]*#\1Misal Admin#' \
  -e 's#\(name="description" content="\)[^"]*#\1Administración del Missale Mozarabicum.#' build/web_admin/index.html
sed -i -e 's#"name": "[^"]*"#"name": "Administración · Missale Mozarabicum"#' \
  -e 's#"short_name": "[^"]*"#"short_name": "Misal Admin"#' \
  -e 's#"description": "[^"]*"#"description": "Administración del Missale Mozarabicum."#' build/web_admin/manifest.json

# Service worker sin caché: siempre se ve la última versión publicada
for web in web web_mozarabic web_admin; do
  cp tool/service_worker_sin_cache.js "build/$web/flutter_service_worker.js"
done
grep -q 'Administración' build/web_admin/index.html
echo "Las tres webs están listas."
