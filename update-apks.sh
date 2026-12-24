#!/bin/bash
# Publica en la web los APK de la última release de PetWatch1.
# Lo llama el webhook de n8n o se ejecuta a mano. Necesita gh y python3.
#
# Descarga en una carpeta temporal, comprueba tamaño, SHA-256 y firma, y solo
# entonces publica. Si algo falla, la descarga publicada se queda como estaba.
# Al final escribe downloads/release.json, de donde la web saca versión, fecha,
# tamaño y SHA-256.
#
# Uso: update-apks.sh [--force]    (--force repite aunque ya esté al día)

set -euo pipefail

DOWNLOADS_DIR="${DOWNLOADS_DIR:-/home/ubuntu/petwatch-showcase/downloads}"
REPO_DIR="${REPO_DIR:-/home/ubuntu/PetWatch1}"

mkdir -p "$DOWNLOADS_DIR"
cd "$REPO_DIR"

TAG=$(gh release view --json tagName -q '.tagName' 2>/dev/null || true)
if [ -z "$TAG" ]; then
    echo "ERROR: no hay releases o gh no tiene acceso" >&2
    exit 1
fi

MOBILE_APK="PokemonPet-Mobile-${TAG}.apk"
WEAROS_APK="PokemonPet-WearOS-${TAG}.apk"
MANIFEST="$DOWNLOADS_DIR/release.json"

if [ "${1:-}" != "--force" ] && [ -f "$DOWNLOADS_DIR/$MOBILE_APK" ] \
    && [ -f "$DOWNLOADS_DIR/$WEAROS_APK" ] && grep -qF "\"version\": \"$TAG\"" "$MANIFEST" 2>/dev/null; then
    echo "Ya está al día: $TAG"
    exit 0
fi

echo "Actualizando a $TAG..."

# Dentro de DOWNLOADS_DIR para que el mv final sea atómico
TMP=$(mktemp -d "$DOWNLOADS_DIR/.nuevo-XXXXXX")
trap 'rm -rf "$TMP"' EXIT

gh release download "$TAG" -p "$MOBILE_APK" -p "$WEAROS_APK" -D "$TMP"
gh release view "$TAG" --json tagName,publishedAt,assets > "$TMP/gh.json"

python3 - "$TMP" "$MOBILE_APK" "$WEAROS_APK" <<'PY'
import hashlib, json, os, struct, sys

tmp, mobile, wearos = sys.argv[1:4]
with open(os.path.join(tmp, "gh.json"), encoding="utf-8") as f:
    release = json.load(f)
assets = {a["name"]: a for a in release["assets"]}


def firmado(data):
    """True si el APK lleva bloque de firma v2 o posterior (obligatorio aquí:
    minSdk es 26 en el móvil y 31 en el reloj). No valida la firma en sí."""
    fin = data.rfind(b"PK\x05\x06")
    if fin < 0:
        return False
    directorio = struct.unpack("<I", data[fin + 16:fin + 20])[0]
    return data[directorio - 16:directorio] == b"APK Sig Block 42"


def revisar(nombre):
    with open(os.path.join(tmp, nombre), "rb") as f:
        data = f.read()
    sha = hashlib.sha256(data).hexdigest()
    asset = assets[nombre]
    if len(data) != asset["size"]:
        sys.exit(f"ERROR: {nombre} está incompleto")
    # Las versiones antiguas de gh no devuelven "digest"
    if asset.get("digest") and asset["digest"] != "sha256:" + sha:
        sys.exit(f"ERROR: el SHA-256 de {nombre} no coincide con el de la release")
    if not firmado(data):
        sys.exit(f"ERROR: {nombre} no está firmado; Android no lo instalaría. No se publica.")
    return {"file": nombre, "size": len(data), "sha256": sha}


salida = {
    "version": release["tagName"],
    "date": release["publishedAt"],
    "mobile": revisar(mobile),
    "wearos": revisar(wearos),
}
with open(os.path.join(tmp, "release.json"), "w", encoding="utf-8") as f:
    json.dump(salida, f, indent=2)
    f.write("\n")
PY

chmod 644 "$TMP/$MOBILE_APK" "$TMP/$WEAROS_APK" "$TMP/release.json"
mv -f "$TMP/$MOBILE_APK" "$TMP/$WEAROS_APK" "$DOWNLOADS_DIR/"
ln -sfn "$MOBILE_APK" "$DOWNLOADS_DIR/PokemonPet-Mobile-latest.apk"
ln -sfn "$WEAROS_APK" "$DOWNLOADS_DIR/PokemonPet-WearOS-latest.apk"
mv -f "$TMP/release.json" "$MANIFEST"

# Borra los APK de versiones anteriores
find "$DOWNLOADS_DIR" -maxdepth 1 -name "PokemonPet-*.apk" \
    -not -name "$MOBILE_APK" -not -name "$WEAROS_APK" -not -name "*-latest.apk" -delete

echo "Publicado $TAG"
cat "$MANIFEST"
