#!/usr/bin/env python3
"""Rassemble, pour une liste d'échantillons, les gènes BUSCO single-copy
(séquences nucléotidiques .fna) communs, un fichier FASTA par gène.

Usage : python3 02_collect_genes.py <liste_echantillons> <prefixe_sortie> [min_frac]
Lu    : busco_out/busco_<echantillon>/run_*/busco_sequences/single_copy_busco_sequences/*.fna
Écrit : <prefixe_sortie>/genes_fna/<BUSCO_ID>.fna
"""
import sys, os, glob, collections
from pathlib import Path

list_file, prefix = sys.argv[1], sys.argv[2]
min_frac = float(sys.argv[3]) if len(sys.argv) > 3 else 1.0

samples = [l.strip() for l in open(list_file) if l.strip()]
genes = collections.defaultdict(dict)

for s in samples:
    pattern = f"busco_out/busco_{s}/run_*/busco_sequences/single_copy_busco_sequences/*.fna"
    files = glob.glob(pattern)
    if not files:
        print(f"ATTENTION : aucun .fna trouvé pour {s}")
    for f in files:
        seq = "".join(l.strip() for l in open(f) if not l.startswith(">"))
        genes[Path(f).stem][s] = seq

outdir = f"{prefix}/genes_fna"
os.makedirs(outdir, exist_ok=True)
kept = 0
for g, d in genes.items():
    if len(d) >= min_frac * len(samples):
        with open(f"{outdir}/{g}.fna", "w") as out:
            for s, seq in d.items():
                out.write(f">{s}\n{seq}\n")
        kept += 1
print(f"[{prefix}] {kept} gènes retenus sur {len(genes)} "
      f"({len(samples)} échantillons, min_frac={min_frac})")
