# Periodic RI-RS GW and RPA in CP2K: results independent of the atom positions in the cell

Benchmark of a CP2K pull request with two fixes for periodic RI-RS GW and RPA (`gw_ri_rs_small_cell_full_kp_*`) on odd (Γ-centred) k meshes. With the current CP2K master (commit 0fa5e2d5b4), quasiparticle energies and RPA correlation energies of cells with several atoms change when all atoms are moved together inside the cell. With both fixes they do not: for H₂ in a 15 Å box (5x5x5, eight placements) the spread of the HOMO correlation self-energy Re Σc(iω₁) drops from 16.2 meV to 0.003 meV and the spread of the HF gap from 55 meV to 0 meV. Even (shifted) k meshes are unchanged.

1. **Average around Γ.** The average over the q points around Γ that replaces V_ll'(q = 0) and W_ll'(q = 0) ran over values carrying the phase exp(i q·(r_l − r_l')) of the RI-RS grid points r_l, r_l' folded into the cell; the fix averages exp(−i q·(r_l − r_l')) V_ll'(q), which is smooth in q (same for W).
2. **Atom phase.** The vectors that charge-neutralise χ(q) lacked the Bloch phase exp(2πi q·τ_A) of the atom A of each RI function (τ_A: fractional coordinate of atom A folded into the cell); the fix multiplies them by it.

All runs: PBE, GTH pseudopotentials, 16 MPI ranks × 8 OpenMP threads per node, Noctua 2 (PC2). The H₂ runs use aug-DZVP-MOLOPT-GTH-tier-2.

## h2_box_8_placements/
H₂ (bond 0.741 Å along z) in a 15 Å cubic box, 5x5x5, no RI-RS grid optimisation, eight placements of the molecule: `centre` (bond centre at the box centre), `corner` (at the box corner), `atomcross` (bond across the box face z = 0), `gridcross` (x = y = 0.3 Å), `inside` (3, 3, 3 Å), `z7.0`, `z7.2`, `z8.0` (bond centre at that z, x = y = 7.5 Å). Each folder holds the input and the outputs and band-structure files of three test builds; all three print Σc(iω) of the HOMO, which changes no number:
- `mMs`: the current CP2K master 0fa5e2d5b4,
- `mAPs`: atom phase alone,
- `mPhB`: both fixes.

Spread over the eight placements (max − min), from `table_master_vs_atom_phase_only.txt` and `table_master_vs_both.txt`:

| | current CP2K master | atom phase alone | both fixes |
|---|---|---|---|
| Re Σc(iω₁) of the HOMO | 16.2 meV | 3.1 meV | 0.003 meV |
| HF gap | 55 meV | 55 meV | 0 meV |
| G0W0 gap | 43 meV | 51 meV | 6 meV |

The remaining 6 meV of the G0W0 gap come from the analytic continuation.

## h2_placements_average_around_gamma/
Fix of the average around Γ alone: `mMaster` = the current CP2K master 0fa5e2d5b4, `mPhM` = the same plus the fix of the average around Γ. `table.py` writes `table.txt` (G0W0 gap, HF gap, Σx of the HOMO per run). Spread of the HF gap over the placements:
- H₂ crystal of regtest 11 (3 Å cubic cell), 3x3x3, five placements (`h2crys_{i,iv,v,vi,vii}_noopt`): 187 meV → 0 meV,
- same crystal, 5x5x5, three placements (`h2crys_{i,iv,vii}_k5`): 39 meV → 0 meV,
- H₂ in the 15 Å box, 5x5x5, box centre and box corner (`box15_k5_{centre,corner}`): 54 meV → 1 meV.

## crystals/
Crystals of the periodic RI-RS G0W0 benchmark, inputs unchanged (bulk 12x12x12, monolayers 16x16x1; aug-SZV-MOLOPT-GTH-tier-2 and aug-TZVP-MOLOPT-GTH-tier-2), plus meshes 7x7x7 to 10x10x10 (bulk) and 14x14x1, 15x15x1 (monolayers) with aug-SZV-MOLOPT-GTH-tier-2.
- Fix of the average around Γ (`summary.txt`, `per_crystal_table.txt`, `results.json`; column M = the current CP2K master 0fa5e2d5b4, V2 = M with the list of cells for the three-centre integrals of cp2k/cp2k#6750, V2P = V2 with the fix of the average around Γ): on the even meshes all 24 gaps computed with the fix (14 crystals with aug-SZV-MOLOPT-GTH-tier-2, 10 with aug-TZVP-MOLOPT-GTH-tier-2) are unchanged to 1 meV. On odd meshes the MgO and LiF gaps rise by 11 meV (7x7x7) and 5–6 meV (9x9x9) toward the even-mesh values (LiF: 14.274 → 14.285 eV at 7x7x7; 14.287, 14.295, 14.297 eV at 8x8x8, 10x10x10, 12x12x12); GaAs 7x7x7 +4 meV; Si, MoS₂ and WSe₂ monolayers ≤ 1 meV. V2 equals M on these odd meshes, so the change is due to the fix of the average around Γ. TiO₂ anatase (12x12x12, aug-TZVP-MOLOPT-GTH-tier-2) was run with M and V2 only: 3.743 eV both.
- Atom phase alone (`crystal_gaps_master_vs_atom_phase.txt`): 34 cases (odd and even meshes), G0W0, G0W0+SOC and HF gaps change by at most 1 meV.

## regtests/
`reference_values.txt`: the 13 reference values in 6 tests that change, old → new, and which fix changes them. Average around Γ: regtest-gw-realspace-kp 11 (HOMO −9.883 → −10.223 eV, LUMO 24.121 → 24.107 eV, G0W0 gaps 34.003 → 34.330 eV) and 12 (G0W0 indirect gap 23.391 → 23.328 eV, direct gap 24.993 → 24.923 eV). Atom phase: regtest-gw-realspace-kp 17 (HOMO −15.305 → −15.389 eV, G0W0 indirect gap 19.900 → 20.007 eV) and regtest-rpa-realspace-kp 01–03 (RPA correlation energy by −0.39, −0.38 and +2.97 meV, and the reference value M011 of tests 01 and 02). Full regtest run with the new references (2 MPI × 2 OpenMP, 6743 of the CI's 6979 tests): 6742 of 6743 correct; `QS/regtest-rtbse-gxac/h2_pade_ft` aborts in the same way with the current CP2K master.

## patches/
The two commits as `git format-patch` files on the current CP2K master 448544f629: `0001` average of V and W around Γ, `0002` Bloch phases of the atoms in the charge neutralisation of χ(q).
