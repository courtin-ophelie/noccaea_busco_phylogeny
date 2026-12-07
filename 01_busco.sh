#!/bin/bash
# BUSCO en job array : un job par génome listé dans samples_todo.txt.
# Usage (depuis $WORKDIR, après `source config/config.sh`) :
#   sbatch --array=1-$(wc -l < samples_todo.txt) $REPO_DIR/scripts/01_busco.sh
#SBATCH -J busco
#SBATCH -c 8
#SBATCH --mem=64G
#SBATCH -t 48:00:00
#SBATCH -o logs/busco_%A_%a.out
#SBATCH -e logs/busco_%A_%a.err

module load ${MODULE_MINICONDA}
module load ${MODULE_BUSCO}
set -euo pipefail

cd "${WORKDIR}/busco_out"
SAMPLE=$(sed -n "${SLURM_ARRAY_TASK_ID}p" ../samples_todo.txt)
echo "BUSCO sur ${SAMPLE}"

# -l avec le chemin complet : aucun téléchargement (pas d'internet sur les nœuds)
busco -i ../genomes/${SAMPLE}.fa \
      --out busco_${SAMPLE} \
      -l "${BUSCO_LINEAGE_DIR}" \
      -m geno \
      -c 8
