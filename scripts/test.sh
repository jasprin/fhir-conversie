#!/usr/bin/env bash
# Zet de testberichten van een conversie om en vergelijkt de uitvoer met expected/.
#
#   scripts/test.sh <richting> [<gegevensdienst>]     bijvoorbeeld: scripts/test.sh r4-stu3 LaboratoryResults
#   UPDATE=1 scripts/test.sh ...                      schrijft de uitvoer naar expected/ (daarna reviewen!)
#   VALIDATOR_JAR=pad/validator_cli.jar              standaard validator_cli.jar in de root van de repo
#   EXTRA_ARGS='...'                                 extra opties voor de Validator, bijvoorbeeld -no-http-access
#
# Draait de HL7 FHIR Validator als HTTP-dienst (B06): een transform vraagt anders om een terminologieserver.
# Instellingen per richting staan in conversies/<richting>/conversie.env.
set -euo pipefail

RICHTING=${1:?geef de richting, bijvoorbeeld r4-stu3}
DIENST=${2:-}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
DIR="$ROOT/conversies/$RICHTING"
JAR=${VALIDATOR_JAR:-$ROOT/validator_cli.jar}
PORT=${PORT:-8090}
BUILD="$ROOT/build/$RICHTING"

[ -f "$JAR" ] || { echo "Validator niet gevonden: $JAR (zet VALIDATOR_JAR of download validator_cli.jar)"; exit 2; }
# shellcheck disable=SC1091
source "$DIR/conversie.env"

args=(server "$PORT" -version "$BRON_VERSIE" -tx n/a ${EXTRA_ARGS:-})
for p in $PACKAGES; do args+=(-ig "$p"); done
while IFS= read -r m; do args+=(-ig "$m"); done < <(find "$DIR/maps" -name '*.map' | sort)

mkdir -p "$BUILD"
java -Xmx4g -jar "$JAR" "${args[@]}" > "$BUILD/validator.log" 2>&1 &
PID=$!
trap 'kill $PID 2>/dev/null' EXIT

echo "Validator start (log: build/$RICHTING/validator.log) ..."
for _ in $(seq 1 180); do
  curl -sf "http://localhost:$PORT/openapi.json" > /dev/null && break
  kill -0 $PID 2>/dev/null || { echo "Validator gestopt; zie de log"; exit 2; }
  sleep 2
done

fouten=0
for dienst in "$DIR"/tests/*/; do
  naam=$(basename "$dienst")
  [ -z "$DIENST" ] || [ "$DIENST" = "$naam" ] || continue
  mkdir -p "$BUILD/$naam" "$dienst/expected"
  for f in "$dienst"/input/*.json; do
    b=$(basename "$f")
    uit="$BUILD/$naam/$b"
    curl -s -X POST "http://localhost:$PORT/transform?map=$BUNDLE_MAP" \
      -H 'Content-Type: application/fhir+json' -H 'Accept: application/fhir+json' \
      --data @"$f" > "$uit"
    if [ "${UPDATE:-0}" = 1 ]; then
      cp "$uit" "$dienst/expected/$b"; echo "bijgewerkt  $naam/$b"
    elif cmp -s "$uit" "$dienst/expected/$b"; then
      echo "ok          $naam/$b"
    else
      echo "VERSCHIL    $naam/$b"; fouten=$((fouten + 1))
      diff <(python3 -m json.tool "$dienst/expected/$b" 2>/dev/null) <(python3 -m json.tool "$uit") | head -20 || true
    fi
  done
done

[ "$fouten" = 0 ] || { echo "$fouten bericht(en) wijken af van expected/"; exit 1; }
