#!/bin/bash
#SBATCH -N 1
#SBATCH --exclusive
#SBATCH --mem=0
# each list line: <folder> <binary tag> <MPI ranks> <OpenMP threads>; input <folder>/<folder>.inp
module load DefaultModules toolchain/foss/2025b
B=<directory with the CP2K binaries>
export OMP_PLACES=cores OMP_PROC_BIND=close OPENBLAS_NUM_THREADS=1 OMP_STACKSIZE=256M
cat $1 | while read d t nt omp; do
  cd $SLURM_SUBMIT_DIR/$d
  OMP_NUM_THREADS=$omp CP2K_DATA_DIR=$B/runtime_$t/data LD_LIBRARY_PATH=$B/runtime_$t:$LD_LIBRARY_PATH \
    srun -n $nt -c $omp --cpu-bind=cores $B/runtime_$t/cp2k.psmp -i $d.inp -o ${d}_$t.out > ${d}_$t.log 2>&1 < /dev/null
  [ -f bandstructure_SCF_and_G0W0 ] && mv bandstructure_SCF_and_G0W0 bandstructure_SCF_and_G0W0_$t
done
