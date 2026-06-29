# 📷 FPS Culling Limiter for Lightroom

[![Lua](https://img.shields.io/badge/Language-Lua-blue.svg)](https://www.lua.org)
[![Lightroom SDK](https://img.shields.io/badge/Lightroom%20SDK-6.0%2B-orange.svg)](https://developer.adobe.com/lightroom/classic/sdk/)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

**Plugin para Adobe Lightroom Classic**

Identifica e marca em vermelho automaticamente as fotos que excedem um limite determinado de capturas por segundo.

---

## 🤔 Por que usar?

Ao fotografar é comum acumular dezenas de frames quase idênticos no mesmo segundo, e algumas plataformas possuem limite de fotos por segundo no upload.

---

## ✨ Funcionalidades e características

| Recurso | Descrição |
|---|---|
| 🕐 **Agrupamento por segundo** | Lê o campo `dateTimeOriginal` de cada foto para identificar capturas no mesmo instante. |
| 🔤 **Desempate por nome de arquivo** | Quando há empate no mesmo segundo, ordena pelo `fileName` — garantindo resultados consistentes e reproduzíveis. |
| 🔴 **Marcação em vermelho** | As fotos excedentes recebem o rótulo de cor vermelha na grade do Lightroom. |
| ⚡ **Processamento não-bloqueante** | Usa `LrProgressScope` com yields assíncronos para não travar o Lightroom em catálogos grandes. |
| 🧩 **Lógica isolada** | A lógica de negócio fica separada das APIs da Adobe, facilitando testes em Lua puro. |

---

## 📁 Estrutura do repositório

```
fps-culling-limiter-for-lightroom.lrplugin/
├── Info.lua           # Manifesto do plugin (metadados para o Lightroom)
├── MarkExceeding.lua  # Ponto de entrada: UI, fluxo e acesso ao catálogo
└── ExceedLogic.lua    # Lógica pura: agrupamento, ordenação e cálculo de limites
```

---

## 🚀 Instalação e Pré-requisitos

> ⚠️ **Importante:** O plugin depende do metadado de tempo exato da foto (`dateTimeOriginal`). Certifique-se de que sua câmera registra os segundos nos arquivos e que os metadados estejam presentes no catálogo do Lightroom.

### 1. Baixar o plugin

#### 1.1 **Via Git** — clone direto em qualquer pasta

```bash
git clone https://github.com/jonasschumacher/fps-culling-limiter-for-lightroom.git
```

#### 1.2 **Via Download** — clique em **Code › Download ZIP** e extraia o conteúdo baixado

### 2. Adicionar ao Lightroom Classic

1. Abra o Lightroom Classic.
2. Vá em **Arquivo › Gerenciador de Plug-ins…** (ou `Ctrl+Alt+Shift+,` / `Cmd+Option+Shift+,`).
3. Clique em **Adicionar**.
4. Navegue até a pasta extraída/clonada e certifique-se de selecionar a pasta/arquivo que termina em `.lrplugin` (`fps-culling-limiter-for-lightroom.lrplugin`).
5. Confirme que o plugin aparece com o círculo verde **"Instalado e ativo"**. ✅

---

## 💻 Como usar

1. Na **Grade** da Biblioteca (`Library Grid View`), selecione as fotos que deseja analisar.
2. No menu superior, acesse **Biblioteca › Extras do Plug-in › Marcar fotos excedentes por segundo**.
3. Informe o **limite máximo de fotos por segundo** (ex.: `12`).
4. Confirme a quantidade de fotos a processar.
5. Aguarde o processamento.

---

## 📄 Licença

Distribuído sob a licença MIT. Consulte o arquivo [LICENSE](LICENSE) para mais detalhes.
