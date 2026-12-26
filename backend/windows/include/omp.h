// Substitui o OpenMP no mc_sim.exe: o MSVC não aceita as diretivas "simd" do McLics e as ignora, então os modos de
// CPU deste executável usam uma thread só. O app roda a CPU pelo mc_sim_cpu.exe (g++), que usa todas.
#ifndef MCLICS_WIN_OMP_H_
#define MCLICS_WIN_OMP_H_
static inline int omp_get_max_threads(void) { return 1; }
static inline int omp_get_thread_num(void) { return 0; }
#endif
