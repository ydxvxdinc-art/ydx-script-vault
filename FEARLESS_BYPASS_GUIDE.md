# Fearless Bypass — Guia para ChatGPT

## O que é este arquivo

`scripts/fearless_bypass.lua` é um script Lua com **todos os identificadores locais renomeados**. Nenhuma linha de lógica foi alterada: corpos de função, ordem de chamadas, strings, chaves de tabela, propriedades Roblox, APIs nativas e palavras-chave permanecem idênticos.

## Como os nomes foram mudados

- Esquema: cada nome local virou um token curto no formato `x` + 2 letras minúsculas + 2 dígitos (ex.: `xjl46`, `xqp85`, `xcy57`).
- Foram **546 nomes** renomeados em **3.951 ocorrências**.
- Todos os nomes novos são **únicos** (sem colisões) e o gerador usou seed fixo (`20261213`), então o resultado é reproduzível.

### Regras que foram preservadas

- `strings` e `comentários` — **não** foram tocados.
- Chaves de tabela (`.campo` e `["campo"]`) — **não** foram tocadas.
- Propriedades Roblox, APIs nativas (`GetService`, `game`, ...) e palavras-chave Lua — **não** foram tocadas.
- Corpo das funções e ordem de chamadas — **idênticos**.

## Prompt pronto para colar no ChatGPT

```text
Você está recebendo um script Lua (Roblox) chamado fearless_bypass.lua.
Todos os identificadores locais foram renomeados para tokens curtos no formato x?? (ex.: xjl46, xqp85, xcy57).

REGRAS OBRIGATÓRIAS:
1. MANTENHA os nomes renomeados exatamente como estão. NUNCA tente adivinhar ou trocar por outros nomes.
2. Não altere corpos de função, ordem de chamadas, strings, chaves de tabela (campo e ["campo"]), propriedades Roblox, APIs nativas nem palavras-chave Lua.
3. Corrija ou ajuste apenas o que eu pedir, usando SEMPRE os nomes atuais do script.
4. Se precisar criar uma variável ou função nova, use o mesmo padrão x?? e me informe o nome escolhido.

TAREFA: [escreva aqui o que você quer que eu arrume no script].
```

## Prompt — corrigir a mira silenciosa

```text
Você está recebendo um script Lua (Roblox) chamado fearless_bypass.lua.
Todos os identificadores locais foram renomeados para tokens curtos no formato x?? (ex.: xhl60, xaz13, xoh37).
Você NÃO deve trocar os nomes atuais pelos nomes antigos.

PROBLEMA: a mira silenciosa não está funcionando. O jogador atira normalmente, mas os tiros não são redirecionados para o alvo dentro do FOV.

PONTOS DO CÓDIGO PARA INVESTIGAR (use como ponto de partida):
- Linha 50: config padrão `SilentAimEnabled = true`. Confira se o carregamento de estado (linhas ~120-130) não está sobrescrevendo para false.
- `xaz13` é o mapa de handlers por nome de remoto. `xaz13["Fire"]` (linha 2811) e `xaz13["Melee"]` (linha 2894) são os handlers que escrevem `payload.aimDir` com a direção até o alvo. Verifique se o nome "Fire" bate com o remoto real do jogo e se esses handlers estão sendo chamados de fato — veja `_G.YDX_FC_REMOTE_HANDLERS_BY_NAME` (linha 2933) e os proxies a partir da linha 2929.
- `GetBestSilentAimTarget` (definido na linha 2444) escolhe o alvo dentro do FOV, com lead por ping via `xhd91` (linha 2426). Confira se ele retorna nil por causa de FOV, WallCheck ou AimBone.
- `SolveNoSpreadRecoilDir` (linha 2521) resolve recoil/spread inversos. Ele só atua numa janela de 0,2s após o tiro (linha 2523) — verifique se essa condição está bloqueando o resultado.
- `xoh37.compute` é hookado na linha 875; `xhl60` (linha 3572) é a mira visual no RenderStep.
- O campo escrito é `payload.aimDir`. Confira se o remoto real do jogo lê esse campo e se a ordem dos argumentos confere.

TAREFA:
1. Diagnostique a causa provável de os tiros não serem redirecionados.
2. Corrija o código mantendo TODOS os nomes renomeados atuais.
3. Não altere strings, chaves de tabela, propriedades Roblox, APIs nativas nem a ordem das chamadas, a menos que seja estritamente necessário para a correção — e nesse caso explique o porquê.
4. Entregue o script corrigido completo e um resumo do que mudou e por quê.

REGRAS OBRIGATÓRIAS:
- MANTENHA os nomes x?? exatamente como estão. NUNCA tente adivinhar ou restaurar nomes antigos.
- Se precisar criar variável ou função nova, use o mesmo padrão x?? e me informe o nome escolhido.
```

## Como usar

1. Abra `scripts/fearless_bypass.lua` e copie todo o conteúdo.
2. Cole no ChatGPT junto com um dos dois prompts acima (o geral ou o da mira silenciosa).
3. Ao receber o script de volta, me envie que eu valido (luau-compile, ASCII 0) e publico.

## Observações

- O mapa completo de nomes está em `scripts/fearless_bypass_names.txt` (arquivo separado, não entra no prompt).
- Arquivo do executor (mirror): `C:/Users/ydxvxd/AppData/Local/Potassium/workspace/fearless_bypass.lua`.
- Catálogo atualizado em `scripts.json`, `loader.lua` e `index.html`.
