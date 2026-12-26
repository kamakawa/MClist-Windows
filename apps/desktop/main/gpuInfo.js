// Descobre se o computador tem uma placa que o modo GPU (CUDA) pode usar.
// Sem dependência do Electron, para poder ser testado com `npm test`.
const { execFile } = require("child_process");
const fs = require("fs");
const path = require("path");

// O mc_sim.exe é compilado com CUDA 13 (backend/windows/build-gpu.ps1): exige driver 580 ou mais novo e placa Turing
// (compute capability 7.5) ou mais nova. No Linux depende do CUDA Toolkit de quem compila, então nada é exigido.
const WINDOWS_MIN_DRIVER = 580;
const WINDOWS_MIN_COMPUTE = 7.5;

// Saída de nvidia-smi --query-gpu=name,driver_version,compute_cap --format=csv,noheader. O simulador usa a placa 0.
function parseGpuQuery(text, { windows }) {
  const [name, driver, compute] = String(text || "").split(/\r?\n/)[0].split(",").map((v) => v.trim());
  if (!name || !driver) return { available: false, reason: "gpuNotFound" };
  const info = { available: true, name, driver };
  if (windows && parseFloat(compute) < WINDOWS_MIN_COMPUTE) return { ...info, available: false, reason: "gpuOldCard" };
  if (windows && parseFloat(driver) < WINDOWS_MIN_DRIVER) {
    return { ...info, available: false, reason: "gpuOldDriver", minDriver: String(WINDOWS_MIN_DRIVER) };
  }
  return info;
}

// O nvidia-smi vem com o driver da NVIDIA, tanto no Windows quanto no Linux.
function nvidiaSmi(windows) {
  const inSystem32 = path.join(process.env.SystemRoot || "C:\\Windows", "System32", "nvidia-smi.exe");
  return windows && fs.existsSync(inSystem32) ? inSystem32 : "nvidia-smi";
}

function detectGpu({ windows }) {
  const args = ["--query-gpu=name,driver_version,compute_cap", "--format=csv,noheader"];
  return new Promise((resolve) => {
    execFile(nvidiaSmi(windows), args, { timeout: 10000, windowsHide: true }, (err, stdout) => {
      resolve(parseGpuQuery(err ? "" : stdout, { windows }));
    });
  });
}

module.exports = { detectGpu, parseGpuQuery };
