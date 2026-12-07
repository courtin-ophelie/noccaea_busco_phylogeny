#!/bin/bash
# Prépare les listes d'échantillons (et, en option, les liens vers les assemblages).
# Usage : source config/config.sh
#         bash scripts/00_prepare_lists.sh [dossier_source_des_assemblages]
# Les noms de fichiers sont nettoyés (points -> _) : NCae_x_1.1.fasta -> NCae_x_1_1.fa
set -euo pipefail
: "${WORKDIR:?Faire dabord : source config/config.sh}"
cd "$WORKDIR"
mkdir -p genomes logs busco_out

if [ $# -ge 1 ]; then
  for f in "$1"/*.fasta "$1"/*.fa; do
    [ -e "$f" ] || continue
    b=$(basename "$f"); b=${b%.fasta}; b=${b%.fa}
    ln -sf "$(readlink -f "$f")" "genomes/${b//./_}.fa"
  done
fi

ls genomes/*.fa | xargs -n1 basename | sed 's/\.fa$//' > samples_all.txt
grep "^${NCAE_PREFIX}" samples_all.txt > samples_ncae.txt
grep -qx "${NOCCAEA_OUTGROUP_SAMPLE}" samples_all.txt \
  || { echo "ERREUR : ${NOCCAEA_OUTGROUP_SAMPLE} absent de genomes/"; exit 1; }
grep -qx "${OUTGROUP_ALL}" samples_all.txt \
  || { echo "ERREUR : ${OUTGROUP_ALL} absent de genomes/"; exit 1; }
{ cat samples_ncae.txt; echo "${NOCCAEA_OUTGROUP_SAMPLE}"; } > samples_noccaea.txt

# Génomes sans résultat BUSCO (à lancer)
: > samples_todo.txt
while read -r s; do
  ls busco_out/busco_${s}/short_summary*.txt >/dev/null 2>&1 || echo "$s" >> samples_todo.txt
done < samples_all.txt

wc -l samples_all.txt samples_ncae.txt samples_noccaea.txt samples_todo.txt
