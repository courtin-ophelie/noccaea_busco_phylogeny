#!/bin/bash
# Alignement (MAFFT), nettoyage (trimAl), concaténation, arbre ML (IQ-TREE).
# Usage (depuis $WORKDIR, après `source config/config.sh`) :
#   sbatch -J phylo_noccaea $REPO_DIR/scripts/03_phylo.sh noccaea "$OUTGROUP_NOCCAEA"
#   sbatch -J phylo_all     $REPO_DIR/scripts/03_phylo.sh all     "$OUTGROUP_ALL"
#SBATCH -c 16
#SBATCH --mem=32G
#SBATCH -t 48:00:00
#SBATCH -o logs/phylo_%x_%j.out
#SBATCH -e logs/phylo_%x_%j.err

PREFIX=$1
OUTGROUP=$2

module load ${MODULE_MAFFT}
module load ${MODULE_TRIMAL}
module load ${MODULE_IQTREE}
set -euo pipefail

cd "${WORKDIR}/${PREFIX}"
mkdir -p aln trim tree

# 1. Alignement + nettoyage (un gène par tâche, 16 en parallèle)
ls genes_fna/*.fna | xargs -P 16 -I{} bash -c '
  g=$(basename {} .fna)
  mafft --auto --quiet {} > aln/$g.aln.fa
  trimal -in aln/$g.aln.fa -out trim/$g.trim.fa -automated1
'
find trim -name "*.trim.fa" -size -1k -delete     # alignements vidés par trimAl

# 2. Concaténation + partitions
python3 "${REPO_DIR}/scripts/concat.py" trim tree/concat.fa tree/partitions.nex

# 3. Arbre ML partitionné, enraciné, supports UFBoot + SH-aLRT
iqtree2 -s tree/concat.fa -p tree/partitions.nex \
        -m MFP+MERGE --rcluster 10 \
        -B 1000 --alrt 1000 \
        -o "${OUTGROUP}" -T AUTO --threads-max 16 \
        --prefix tree/${PREFIX}_concat
