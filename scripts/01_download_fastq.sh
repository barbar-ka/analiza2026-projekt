#!/usr/bin/env bash
# Pobiera parowane FASTQ.gz z ENA dla próbek z config/samples.tsv i sprawdza MD5.
# Użycie: bash scripts/01_download_fastq.sh [katalog_docelowy]   (domyślnie data/raw)
# Ponowne uruchomienie pomija poprawne pliki i wznawia przerwane pobieranie.
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="${1:-$REPO_DIR/data/raw}"
SAMPLES="$REPO_DIR/config/samples.tsv"
ENA_API="https://www.ebi.ac.uk/ena/portal/api/filereport"
PROTO="${ENA_PROTO:-https}"
MAX_TRIES=3

[ -f "$SAMPLES" ] || { echo "Błąd: brak pliku $SAMPLES" >&2; exit 1; }

for tool in curl awk md5sum df wc; do
  command -v "$tool" > /dev/null 2>&1 || { echo "Błąd: brak programu $tool" >&2; exit 1; }
done

if [ -t 2 ]; then PROGRESS="--progress-bar"; else PROGRESS="-sS"; fi

ena_field() {
  awk -F'\t' -v name="$1" '
    NR == 1 { for (i = 1; i <= NF; i++) col[$i] = i
              if (!(name in col)) exit 2
              next }
    { print $col[name] }
  '
}

md5_of() {
  md5sum "$1" | cut -d ' ' -f 1
}

download_run() {
  local run="$1" sample="$2"
  local dir="$OUT_DIR/$run"
  local meta urls md5s sizes
  local url_arr md5_arr size_arr files entry i name
  local url md5 size dest part try ok have free

  echo "== $sample ($run)"

  meta=$(curl -fsS --retry 3 \
    "${ENA_API}?accession=${run}&result=read_run&fields=run_accession,fastq_ftp,fastq_md5,fastq_bytes&format=tsv") \
    || { echo "  Błąd: nie udało się pobrać opisu $run z ENA" >&2; return 1; }

  urls=$(ena_field fastq_ftp <<< "$meta")
  md5s=$(ena_field fastq_md5 <<< "$meta")
  sizes=$(ena_field fastq_bytes <<< "$meta")
  if [ -z "$urls" ]; then
    echo "  Błąd: ENA nie zwróciło plików FASTQ dla $run" >&2
    return 1
  fi

  IFS=';' read -r -a url_arr <<< "$urls"
  IFS=';' read -r -a md5_arr <<< "$md5s"
  IFS=';' read -r -a size_arr <<< "$sizes"

  files=()
  for i in "${!url_arr[@]}"; do
    name="${url_arr[$i]##*/}"
    case "$name" in
      *_1.fastq.gz|*_2.fastq.gz)
        files+=("${url_arr[$i]}|${md5_arr[$i]:-}|${size_arr[$i]:-0}|$name")
        ;;
      *)
        echo "  Pomijam $name (to nie jest plik odczytów parowanych)"
        ;;
    esac
  done
  if [ "${#files[@]}" -ne 2 ]; then
    echo "  Błąd: oczekiwano dwóch plików (_1 i _2), jest ${#files[@]}" >&2
    return 1
  fi

  mkdir -p "$dir" || return 1

  for entry in "${files[@]}"; do
    IFS='|' read -r url md5 size name <<< "$entry"
    dest="$dir/$name"
    part="$dest.part"

    if [ -f "$dest" ]; then
      if [ "$(md5_of "$dest")" = "$md5" ]; then
        echo "  OK (już pobrany): $name"
        continue
      fi
      echo "  Plik $name ma złe MD5 – pobieram od nowa"
      rm -f "$dest"
    fi

    have=0
    [ -f "$part" ] && have=$(wc -c < "$part")
    free=$(( $(df -Pk "$dir" | awk 'NR == 2 { print $4 }') * 1024 ))
    if [ "$free" -lt $(( size - have )) ]; then
      echo "  Błąd: za mało miejsca na dysku dla $name (potrzeba ok. $(( (size - have) / 1000000 )) MB)" >&2
      return 1
    fi

    ok=0
    for (( try = 1; try <= MAX_TRIES; try++ )); do
      echo "  Pobieram $name (próba $try z $MAX_TRIES)"
      if ! curl -fL $PROGRESS --retry 3 -C - -o "$part" "$PROTO://$url"; then
        echo "  Pobieranie przerwane – ponawiam" >&2
        continue
      fi
      if [ "$(md5_of "$part")" = "$md5" ]; then
        mv "$part" "$dest"
        ok=1
        break
      fi
      echo "  MD5 się nie zgadza – kasuję i pobieram od nowa" >&2
      rm -f "$part"
    done

    if [ "$ok" -ne 1 ]; then
      echo "  Błąd: nie udało się pobrać $name" >&2
      return 1
    fi
    echo "  OK: $name"
  done

  echo "  Gotowe: $run"
}

RUNS=$(awk -F'\t' '
  NR == 1 { for (i = 1; i <= NF; i++) col[$i] = i; next }
  NF > 0  { print $col["run"] "\t" $col["sample"] }
' "$SAMPLES")

if [ -z "$RUNS" ]; then
  echo "Błąd: w $SAMPLES nie ma żadnych próbek" >&2
  exit 1
fi

mkdir -p "$OUT_DIR" || exit 1
echo "Katalog: $OUT_DIR"

failed=()
n=0
while IFS=$'\t' read -r run sample; do
  n=$(( n + 1 ))
  download_run "$run" "$sample" < /dev/null || failed+=("$run")
done <<< "$RUNS"

echo
echo "Pobrano: $(( n - ${#failed[@]} )) z $n próbek (katalog: $OUT_DIR)"
if [ "${#failed[@]}" -gt 0 ]; then
  echo "Nieudane: ${failed[*]} – uruchom skrypt ponownie (wznowi pobieranie)." >&2
  exit 1
fi
