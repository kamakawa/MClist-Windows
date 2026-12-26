<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="apps/desktop/renderer/src/assets/logo-dark.png">
  <img src="apps/desktop/renderer/src/assets/logo.png" alt="McLiCS" width="460">
</picture>

### Simulador de Monte Carlo para Cristais Líquidos
#### Edição para Windows e Linux

Um ambiente desktop completo — física, computação de alto desempenho e visualização científica —
para simular, explorar e entender sistemas de cristais líquidos nemáticos.

[![Desenvolvido por Eric Kamakawa](https://img.shields.io/badge/Desenvolvido_por-Eric_Kamakawa-e63946?style=for-the-badge&logo=github&logoColor=white)](https://github.com/kamakawa)

[![Platform](https://img.shields.io/badge/plataforma-Windows_%7C_Linux-0078D4?style=flat-square)](#-como-rodar-no-windows)
[![Backend](https://img.shields.io/badge/n%C3%BAcleo-C%2B%2B_%C2%B7_OpenMP_%C2%B7_CUDA-00599C?style=flat-square&logo=cplusplus&logoColor=white)](#-tecnologias)
[![Languages](https://img.shields.io/badge/idiomas-6-e63946?style=flat-square)](#-internacionalização)
[![Made with React](https://img.shields.io/badge/renderer-React_19-149ECA?style=flat-square&logo=react&logoColor=white)](#-tecnologias)
[![Made with Electron](https://img.shields.io/badge/desktop-Electron_30-47848F?style=flat-square&logo=electron&logoColor=white)](#-tecnologias)

**[Funcionalidades](#-funcionalidades)** ·
**[Como rodar no Windows](#-como-rodar-no-windows)** ·
**[Como rodar no Linux](#-como-rodar-no-linux)** ·
**[Problemas comuns](#-problemas-comuns)** ·
**[Arquitetura](#-arquitetura)**

</div>

<br>

> **Esta é a edição do [McLiCS](https://github.com/kamakawa/McLiCS) que roda em Windows e em Linux.** O
> simulador e a interface são os mesmos do projeto original, que é só para Linux. O `Makefile` e o app
> detectam o sistema em uso.
>
> **Placa de vídeo:** o modo **GPU** funciona com placas **NVIDIA**, nos dois sistemas. Sem uma placa compatível,
> o app avisa o motivo e continua funcionando na **CPU**. Veja [sobre o modo GPU](#-sobre-o-modo-gpu).

<br>

## 🔬 Sobre o projeto

**McLiCS** (*Monte Carlo simulator for Liquid Crystal Systems*) é um software científico que simula
a física de cristais líquidos nemáticos em rede, usando métodos de **Monte Carlo** e **minimização de
energia**. Ele nasceu como projeto de **Iniciação Científica** e cresceu para um ambiente completo:
configurar uma simulação, rodá-la em CPU ou GPU, acompanhar sua execução ao vivo, e explorar os resultados —
inclusive a rede de diretores inteira em **3D**, interativamente — tudo em um único app.

Cristais líquidos ocupam o espaço entre líquidos comuns e sólidos cristalinos, e são a base de
tecnologias como displays (LCD) e sensores ópticos. O McLiCS modela esse comportamento em nível
microscópico — orientação molecular, parâmetro de ordem, transições de fase — e traduz os resultados
em algo que se pode literalmente girar na tela e entender.

<br>

## ⚙️ Funcionalidades

| | |
|---|---|
| 🧊 **Visualização 3D interativa** | O campo diretor completo renderizado em WebGL — órbita, zoom, cortes por plano, setas para moléculas polares, filtro só de defeitos e uma linha do tempo. O corte 2D mostra qualquer camada em qualquer plano. |
| ⚡ **CPU e GPU** | O mesmo modelo físico em CPU (OpenMP), e em GPU NVIDIA (CUDA), no Windows e no Linux. |
| 🧪 **Todos os recursos do simulador** | Potenciais, campo elétrico, *quench*, semente, colunas radiais e geometrias próprias (com gerador de cilindros e cascas), com os erros apontados no campo antes de executar. |
| 📖 **Exemplos prontos** | Seis sistemas do artigo do McLics, a um clique da tela inicial. |
| ⏱️ **Acompanhamento ao vivo** | Pontos concluídos, tempo restante, S e E e o campo diretor enquanto a simulação roda. |
| 📊 **Análise automática** | Gráfico de cada coluna do `po.dat`, calor específico C_V em bulk e um resumo que segue o sentido da varredura. |
| 🔁 **Comparação e réplicas** | Curvas de várias execuções no mesmo gráfico, e a média das que só diferem na semente. |
| 📁 **Organização por execução** | Cada simulação vira uma pasta própria, que pode ser reaberta na tela inicial, editada e usada como condição inicial de outra. |
| 📝 **Notas + relatório em PDF** | Anotações do pesquisador exportadas junto com gráficos e parâmetros em um relatório pronto para compartilhar. |
| 🌍 **Multilíngue** | Interface completa em 6 idiomas: Português, Inglês, Espanhol, Francês, Japonês e Chinês, com as bandeiras desenhadas em SVG para aparecerem também no Windows. |
| 🌙 **Modo escuro/claro** | Tema adaptado em todas as telas, incluindo a própria visualização 3D. |
| 🧭 **Guia de parâmetros embutido** | Explicação de cada parâmetro físico direto no formulário, sem precisar sair do app. |

<br>

## 🚀 Como rodar no Windows

Testado no **Windows 11** com Node.js 22, MSYS2 (MinGW-w64, GCC 15) e Python 3.13.

### Pré-requisitos

| Ferramenta | Para quê | Onde obter |
|---|---|---|
| **Node.js** 20.19+ (ou 22.12+) | Interface (Vite 7) e Electron | [nodejs.org](https://nodejs.org/) |
| **MSYS2** em `C:\msys64` | `make` e `g++` que compilam o núcleo científico | [msys2.org](https://www.msys2.org/) |
| **Python 3** (opcional) | Só para `make test`, que confere o simulador | [python.org](https://www.python.org/downloads/windows/) |
| **Git** | Clonar o repositório | [git-scm.com](https://git-scm.com/download/win) |

**Pacotes do MSYS2.** Abra o terminal **MSYS2 MinGW x64** (não o MSYS2 MSYS) e rode:

```bash
pacman -S --needed make mingw-w64-x86_64-gcc mingw-w64-x86_64-gsl
```

> Instalou o MSYS2 em outra pasta? Defina a variável de ambiente `MSYS2_ROOT` apontando para ela.
> O app usa `<MSYS2_ROOT>\usr\bin\make.exe` e `<MSYS2_ROOT>\mingw64\bin\g++.exe`.

### Passo a passo

```powershell
# 1. Clonar o repositório
git clone https://github.com/kamakawa/MClist-Windows.git
cd MClist-Windows

# 2. (Opcional) Compilar o núcleo científico agora, para conferir se o ambiente está certo
$env:PATH = "C:\msys64\mingw64\bin;C:\msys64\usr\bin;$env:PATH"
cd backend
make CPU                 # gera backend\dist\win-x64\mc_sim_cpu.exe
make test                # opcional: confere o simulador contra resultados conhecidos (usa Python)
cd ..

# 3. Instalar e rodar a interface (renderer) — deixe este terminal aberto
cd apps\desktop\renderer
npm install
npm run dev

# 4. Em OUTRO terminal, instalar e rodar o app desktop
cd apps\desktop\main
npm install
npm start
```

Em modo de desenvolvimento, **cada execução recompila o núcleo automaticamente** antes de rodar, usando
o `make` e o `g++` do MSYS2. A primeira compilação leva alguns instantes; as seguintes só recompilam
o que mudou. Os resultados ficam em `Documentos\McLiCSRuns\run_<número>\`.

### Gerar um instalador

```powershell
cd apps\desktop\main
npm run dist:win         # instalador .exe (NSIS) em apps\desktop\main\dist
npm run dist:dir         # só a pasta do app, sem instalador (mais rápido para testar)
```

O instalador já leva o `mc_sim_cpu.exe` dentro, então **quem instala não precisa do MSYS2 nem do Python**.

> Antes de gerar o instalador, compile o núcleo com `make CPU` e `make GPU`, para existirem o `mc_sim_cpu.exe` e o
> `mc_sim.exe` que o script de empacotamento copia. Sem o `mc_sim.exe`, o instalador sai só com a CPU.

<br>

## 🐧 Como rodar no Linux

### Pré-requisitos

- **Node.js** 20.19+ (ou 22.12+), exigido pelo Vite 7
- **g++** e **GNU Make**
- **GSL** (`libgsl-dev`) e **OpenMP**, para o núcleo científico
- **CUDA Toolkit** (`nvcc`), opcional, só para o modo GPU
- **Python 3**, opcional, só para `make test`

### Passo a passo

```bash
# 1. Clonar o repositório
git clone https://github.com/kamakawa/MClist-Windows.git
cd MClist-Windows

# 2. Compilar o núcleo científico
cd backend
make CPU      # gera backend/dist/linux-x64/mc_sim_cpu
make          # gera também o mc_sim (GPU), se houver nvcc
make test     # opcional: confere o simulador contra resultados conhecidos
cd ..

# 3. Instalar e rodar a interface (renderer); deixe este terminal aberto
cd apps/desktop/renderer
npm install
npm run dev

# 4. Em outro terminal, instalar e rodar o app desktop
cd apps/desktop/main
npm install
npm start
```

Para gerar os instaladores `.AppImage` e `.deb`, compile os dois executáveis (`make CPU` e `make`, com `nvcc`) e
rode `npm run dist:linux` em `apps/desktop/main`.

<br>

## 🩹 Problemas comuns

<details>
<summary><b>A simulação falha logo ao iniciar, com erro de compilação</b></summary>

O MSYS2 não foi encontrado ou faltam pacotes. Confira que existe `C:\msys64\usr\bin\make.exe` (ou
defina `MSYS2_ROOT`) e que os pacotes `make`, `mingw-w64-x86_64-gcc` e `mingw-w64-x86_64-gsl` estão
instalados (comando `pacman` acima). A mensagem aparece na tela *Running*.
</details>

<details>
<summary><b><code>make</code> reclama de "Cannot create temporary file in C:\WINDOWS"</b></summary>

Foi observado ao chamar o `make` do MSYS2 a partir do Git Bash. Rode a compilação pelo
**PowerShell** com o `PATH` ajustado (como no passo 2 acima) ou pelo terminal **MSYS2 MinGW x64**.
</details>

<details>
<summary><b>O Electron abre e fecha na hora (erro <code>Cannot read properties of undefined (reading 'whenReady')</code>)</b></summary>

A variável de ambiente `ELECTRON_RUN_AS_NODE` está definida no seu terminal, o que faz o Electron
rodar como Node puro. Remova-a antes de iniciar:

```powershell
Remove-Item Env:ELECTRON_RUN_AS_NODE
npm start
```
</details>

<details>
<summary><b>Mudei o <code>main.js</code> e nada mudou no app</b></summary>

O Electron só lê o `main.js` ao abrir. Feche a janela e rode `npm start` de novo. Mudanças na pasta
`renderer` entram sozinhas (Vite); basta recarregar com <kbd>Ctrl</kbd>+<kbd>R</kbd>.
</details>

<details>
<summary><b>Erros estranhos de sintaxe no <code>Makefile</code></b></summary>

O `Makefile` precisa de quebras de linha no formato Linux (LF). O repositório já traz um
`.gitattributes` que força isso ao clonar. Se o arquivo veio com quebras do Windows (CRLF) por algum
motivo, clone o repositório novamente em uma pasta limpa.
</details>

<br>

## 🎮 Sobre o modo GPU

O núcleo científico existe em duas versões: CPU (OpenMP) e GPU (CUDA), com o mesmo modelo físico.

**Para usar** basta uma placa NVIDIA e o driver dela. No Windows, a placa precisa ser GTX 16, RTX 20 ou mais nova, com
driver 580 ou mais novo. O app detecta a placa e mostra o nome dela na tela de configuração; se não puder usá-la,
o botão **Executar GPU** fica desativado, com o motivo, e a CPU continua disponível. Placas AMD e Intel não
são usadas, porque o CUDA é exclusivo da NVIDIA.

**Para compilar no Windows** (`make GPU`, ou automaticamente ao executar em modo de desenvolvimento) são necessários:

- **CUDA Toolkit 13**
- **Visual Studio 2022** ou **Build Tools 2022**, com "Desenvolvimento para desktop com C++"
- **[vcpkg](https://github.com/microsoft/vcpkg)**, em `%USERPROFILE%\vcpkg` ou em `VCPKG_ROOT`, que obtém a GSL na primeira vez

O `nvcc` do Windows só trabalha com o compilador da Microsoft, então o `mc_sim.exe` é compilado inteiro por
`backend/windows/build-gpu.ps1`, sem alterar os fontes do núcleo; o que falta nesse compilador está em
`backend/windows/include`. Por isso os modos de CPU do `mc_sim.exe` usam uma thread só: o app roda a CPU pelo
`mc_sim_cpu.exe`.

**Para conferir** se a GPU dá os mesmos resultados que a CPU, e medir a velocidade das duas:

```powershell
cd backend
py -3 tests\compare_cpu_gpu.py dist\win-x64\mc_sim_cpu.exe dist\win-x64\mc_sim.exe
py -3 tests\compare_cpu_gpu.py dist\win-x64\mc_sim_cpu.exe dist\win-x64\mc_sim.exe --bench
```

<br>

## ⚙️ Núcleo científico

A pasta `backend/` traz o **McLics 0.1** (GPL-3.0 ou posterior; veja `backend/LICENSE` e `backend/AUTHORS`), com a
referência completa dos parâmetros em [backend/README.md](backend/README.md). O que muda para quem usava a versão anterior:

- `nk` não existe mais, e as ancoragens `strong` e `strong_ghrl` deram lugar a `rp`, que tem a mesma energia. Arquivos
  antigos continuam abrindo: o app faz a conversão.
- O campo elétrico usa `Ei`, `Ef` e `dE`.
- Direções periódicas precisam de um número **par** de sítios.
- Parâmetros inválidos interrompem a execução com uma mensagem que diz o que corrigir.

<br>

## 🧬 Sobre a física

O McLiCS trabalha com um modelo de rede (*lattice model*) onde cada sítio guarda um **diretor**
molecular. A evolução do sistema segue **mecânica estatística** via Monte Carlo, sob diferentes
potenciais de interação e geometrias:

- **Potenciais:** Lebwohl–Lasher, GHRL (elástico generalizado) e Selinger/Pear
- **Geometrias:** bulk, slab, esfera e geometrias customizadas via arquivo de contorno
- **Ancoragem de superfície:** homeotrópica, planar e variantes acopladas ao GHRL
- **Modos de evolução:** variação térmica, degraus de temperatura, *quench* e campo elétrico

Grandezas analisadas: **parâmetro de ordem (S)**, **energia (E)**, **temperatura** e **transições de
fase** — tudo exportado em `po.dat` e nos snapshots `director_field_*.csv` que alimentam a
visualização 3D.

<br>

## 🏗️ Arquitetura

Três camadas independentes, cada uma fazendo só o que faz de melhor:

```mermaid
flowchart LR
    subgraph Backend["⚙️ Núcleo científico"]
        A["C++ / CUDA<br/>mc_sim · mc_sim_cpu"]
    end
    subgraph Main["🖥️ Processo principal"]
        B["Electron + Node<br/>IPC, arquivos, execução"]
    end
    subgraph Renderer["🎨 Interface"]
        C["React + Vite<br/>Setup · Running · Results"]
    end

    C <-- "IPC (contextBridge)" --> B
    B -- "spawn / arquivos" --> A
    A -- "po.dat · director_field_*.csv" --> B
```

O backend não sabe nada sobre interface — ele só lê um `param.txt` e escreve `.dat`/`.csv`. O processo
principal do Electron orquestra a execução e faz a ponte segura com o sistema de arquivos. O
renderer nunca toca em disco ou processos diretamente: tudo passa pela API exposta via
`contextBridge`, com verificação de caminho em toda leitura de arquivo.

**O que muda entre os dois sistemas**

| Ponto | Linux | Windows |
|---|---|---|
| Compilação do núcleo | `g++` + `make` do sistema | `g++` + `make` do **MSYS2** (`C:\msys64`) |
| Executável gerado | `backend/dist/linux-x64/mc_sim_cpu` | `backend/dist/win-x64/mc_sim_cpu.exe` |
| Compilação com GPU (CUDA) | `nvcc` + `g++` | `nvcc` + **MSVC** (veja [acima](#-sobre-o-modo-gpu)) |
| Instalador | `.AppImage` / `.deb` (`dist:linux`) | `.exe` NSIS (`dist:win`) |

<br>

## 🧱 Tecnologias

<table>
<tr>
<td valign="top">

**Núcleo científico**
<p>
<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/cplusplus/cplusplus-original.svg" width="36" title="C++">
</p>
GSL · OpenMP · CUDA · MinGW-w64 e MSVC (Windows) · Makefile

</td>
<td valign="top">

**Desktop**
<p>
<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/electron/electron-original.svg" width="36" title="Electron">
<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/nodejs/nodejs-original.svg" width="36" title="Node.js">
</p>
electron-builder · IPC seguro (contextBridge)

</td>
<td valign="top">

**Interface**
<p>
<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/react/react-original.svg" width="36" title="React">
<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/javascript/javascript-original.svg" width="36" title="JavaScript">
<img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/vitejs/vitejs-original.svg" width="36" title="Vite">
</p>
React Router · Three.js (WebGL) · CSS custom properties

</td>
</tr>
</table>

<br>

## 🌍 Internacionalização

| 🇺🇸 Inglês | 🇧🇷 Português | 🇪🇸 Espanhol | 🇫🇷 Francês | 🇯🇵 Japonês | 🇨🇳 Chinês |
|---|---|---|---|---|---|

Toda a interface — incluindo o guia de parâmetros e o relatório em PDF — está traduzida nos seis
idiomas acima. No Windows as bandeiras do seletor são desenhadas em SVG, já que o sistema não exibe
emojis de bandeira.

<br>

## 🗺️ Estado atual

- [x] Simulação em CPU no Windows (MinGW-w64) e no Linux
- [x] Modo GPU (CUDA) no Windows e no Linux
- [x] Compilação automática do núcleo em modo de desenvolvimento
- [x] Múltiplas geometrias, potenciais e condições de ancoragem
- [x] Visualização 3D interativa do campo diretor
- [x] Relatórios em PDF com análise automática
- [x] Interface em 6 idiomas, modo claro/escuro
- [x] Empacotamento para Windows (`dist:win`) e Linux (`dist:linux`)
- [ ] Modo GPU em placas AMD e Intel
- [ ] Empacotamento para macOS

<br>

## 🔄 Como acompanhar o projeto original

O histórico do McLiCS está incluído neste repositório, então as mudanças novas de lá entram com um merge:

```bash
git remote add mclics https://github.com/kamakawa/McLiCS.git   # só na primeira vez
git fetch mclics
git merge mclics/master
```

A remoção do suporte a Windows feita no original já está registrada aqui como "não aplicar", e o Git não vai
apagá-lo ao juntar as próximas mudanças. Se houver conflito em um trecho específico do Windows, mantenha a versão
deste repositório.

<br>

---

<div align="center">

### 👨‍💻 Desenvolvido por [Eric Kamakawa](https://github.com/kamakawa)

**Engenharia de Computação — UTFPR**

👨‍🏫 Orientação: **Dr. Rafael Zola** e **Dr. Rodolfo Teixeira**

<br>

*Física + Computação + Engenharia.*

</div>
