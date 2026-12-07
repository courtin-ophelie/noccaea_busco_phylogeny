#!/usr/bin/env python3
"""Concatène des alignements FASTA nettoyés et écrit un fichier de partitions
NEXUS pour IQ-TREE (remplace AMAS). Bibliothèque standard uniquement.

Usage : python3 concat.py <dossier_trim> <sortie_fasta> <sortie_partitions>
"""
import sys, glob, os, collections

trim_dir, out_fa, out_part = sys.argv[1:4]

def read_fasta(path):
    seqs, name = collections.OrderedDict(), None
    for line in open(path):
        line = line.strip()
        if line.startswith(">"):
            name = line[1:].split()[0]
            seqs[name] = []
        elif name and line:
            seqs[name].append(line)
    return {k: "".join(v) for k, v in seqs.items()}

alns = {}
for f in sorted(glob.glob(os.path.join(trim_dir, "*.trim.fa"))):
    a = read_fasta(f)
    if not a:
        continue
    lens = {len(s) for s in a.values()}
    if len(lens) != 1 or 0 in lens:
        print(f"Ignoré : {f}")
        continue
    alns[os.path.basename(f).replace(".trim.fa", "")] = a

taxa = sorted({t for a in alns.values() for t in a})
concat = {t: [] for t in taxa}
parts, pos = [], 0
for gene, a in alns.items():
    L = len(next(iter(a.values())))
    for t in taxa:
        concat[t].append(a.get(t, "-" * L))
    parts.append((gene, pos + 1, pos + L))
    pos += L

with open(out_fa, "w") as o:
    for t in taxa:
        o.write(f">{t}\n{''.join(concat[t])}\n")
with open(out_part, "w") as o:
    o.write("#nexus\nbegin sets;\n")
    for gene, s, e in parts:
        o.write(f"  charset {gene} = {s}-{e};\n")
    o.write("end;\n")

print(f"{len(alns)} gènes, {len(taxa)} taxons, {pos} sites au total")
