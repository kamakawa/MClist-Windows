const test = require("node:test");
const assert = require("node:assert");
const { parseGpuQuery } = require("../gpuInfo");

const windows = { windows: true };

test("placa e driver compatíveis liberam a GPU", () => {
  const info = parseGpuQuery("NVIDIA GeForce RTX 3050 6GB Laptop GPU, 621.47, 8.6\r\n", windows);
  assert.deepStrictEqual(info, { available: true, name: "NVIDIA GeForce RTX 3050 6GB Laptop GPU", driver: "621.47" });
});

test("sem placa NVIDIA (nvidia-smi ausente ou sem saída) fica na CPU", () => {
  assert.strictEqual(parseGpuQuery("", windows).reason, "gpuNotFound");
});

test("driver antigo e placa antiga são recusados no Windows, com o motivo", () => {
  assert.strictEqual(parseGpuQuery("NVIDIA GeForce RTX 3050, 560.94, 8.6", windows).reason, "gpuOldDriver");
  assert.strictEqual(parseGpuQuery("NVIDIA GeForce GTX 1060, 580.88, 6.1", windows).reason, "gpuOldCard");
});

test("no Linux a versão mínima depende do CUDA de quem compilou, então não é exigida", () => {
  assert.strictEqual(parseGpuQuery("NVIDIA GeForce GTX 1060, 535.10, 6.1", { windows: false }).available, true);
});
