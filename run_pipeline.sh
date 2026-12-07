#!/bin/bash
# Soumet tout le pipeline avec dépendances : BUSCO -> collecte -> deux arbres.
# Usage : source config/config.sh ; bash scripts/run_pipeline.sh [dossier_assemblages]
set -euo pipefail
: "${WORKDIR:?}"; : "${REPO_DIR:?}"
bash "${REPO_DIR}/scripts/00_prepare_lists.sh" "$@"
cd "$WORKDIR"

DEP=""
N=$(wc -l < samples_todo.txt)
if [ "$N" -gt 0 ]; then
  JID=$(sbatch --parsable --array=1-"$N" "${REPO_DIR}/scripts/01_busco.sh")
  DEP="--dependency=afterok:${JID}"
fi

CID=$(sbatch --parsable $DEP -J collect -o logs/collect_%j.out --wrap="\
python3 ${REPO_DIR}/scripts/02_collect_genes.py samples_noccaea.txt noccaea ${MIN_FRAC} && \
python3 ${REPO_DIR}/scripts/02_collect_genes.py samples_all.txt all ${MIN_FRAC}")

sbatch --dependency=afterok:${CID} -J phylo_noccaea "${REPO_DIR}/scripts/03_phylo.sh" noccaea "${OUTGROUP_NOCCAEA}"
sbatch --dependency=afterok:${CID} -J phylo_all     "${REPO_DIR}/scripts/03_phylo.sh" all     "${OUTGROUP_ALL}"
