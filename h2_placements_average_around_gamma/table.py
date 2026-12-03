"""H2 placement test of the average around Gamma without the folded-grid phase: G0W0 gap, HF gap and Sigma_x(HOMO) per run (run from h2_placements/)."""
import glob
import re

print(f"{'run':28s} {'G0W0 gap':>9s} {'HF gap':>9s} {'Sigma_x(HOMO)':>14s}   (eV)")
for d in sorted(glob.glob("*_m*")):
    tag = d.rsplit("_", 1)[1]
    out = open(glob.glob(f"{d}/*.out")[0]).read()
    gw = re.findall(r"G0W0 direct band gap \(eV\):\s+(-?\d+\.\d+)", out)[-1]
    hf = re.findall(r"Hartree-Fock with SCF orbitals direct band gap \(eV\):\s+(-?\d+\.\d+)", out)[-1]
    homo = [l.split() for l in open(f"{d}/bandstructure_SCF_and_G0W0_{tag}") if re.match(r"\s+1 \(occ\)\s+1\s", l)][-1]
    print(f"{d:28s} {gw:>9s} {hf:>9s} {homo[5]:>14s}")
