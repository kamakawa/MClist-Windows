// Pede ao Windows para não tratar o simulador, que não tem janela, como tarefa de segundo plano. Sem isto, a simulação
// fica até duas vezes mais lenta quando a janela do app perde o foco ou é minimizada.
// Entra no mc_sim.exe e no mc_sim_cpu.exe e roda antes do main; se o Windows recusar, a simulação segue normalmente.
#define _WIN32_WINNT 0x0A00
#include <windows.h>

static const bool configured = [] {
  PROCESS_POWER_THROTTLING_STATE state = {};
  state.Version = PROCESS_POWER_THROTTLING_CURRENT_VERSION;
  state.ControlMask = PROCESS_POWER_THROTTLING_EXECUTION_SPEED;
  state.StateMask = 0;
  return SetProcessInformation(GetCurrentProcess(), ProcessPowerThrottling, &state, sizeof(state)) != 0;
}();
