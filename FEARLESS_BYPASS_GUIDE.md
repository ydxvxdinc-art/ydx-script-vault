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

## Como usar

1. Abra `scripts/fearless_bypass.lua` e copie todo o conteúdo.
2. Cole no ChatGPT junto com o prompt acima.
3. Ao receber o script de volta, me envie que eu valido (luau-compile, ASCII 0) e publico.

## Observações

- O mapa completo de nomes está em `scripts/fearless_bypass_names.txt` (arquivo separado, não entra no prompt).
- Arquivo do executor (mirror): `C:/Users/ydxvxd/AppData/Local/Potassium/workspace/fearless_bypass.lua`.
- Catálogo atualizado em `scripts.json`, `loader.lua` e `index.html`.
