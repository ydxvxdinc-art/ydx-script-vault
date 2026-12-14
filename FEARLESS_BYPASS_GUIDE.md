# Guia para ChatGPT

## O que é este arquivo

`scripts/fearless_bypass.lua` é um script Lua com todos os identificadores locais renomeados para tokens curtos no formato `x` + 2 letras + 2 dígitos (ex.: `xjl46`, `xqp85`). Nenhuma linha de lógica foi alterada: corpos de função, ordem de chamadas, strings, chaves de tabela, propriedades Roblox, APIs nativas e palavras-chave permanecem idênticos.

Foram 546 nomes renomeados em 3.951 ocorrências. Todos os nomes novos são únicos (sem colisões) e o gerador usou seed fixo, então o resultado é reproduzível.

## Prompt pronto para colar no ChatGPT

```text
Você está recebendo um script Lua (Roblox) com todos os identificadores locais renomeados para tokens curtos no formato x?? (ex.: xjl46, xqp85).

REGRAS OBRIGATÓRIAS:
1. MANTENHA os nomes renomeados exatamente como estão. NUNCA tente adivinhar ou trocar por outros nomes.
2. Não altere corpos de função, ordem de chamadas, strings, chaves de tabela, propriedades Roblox, APIs nativas nem palavras-chave Lua.
3. Corrija ou ajuste apenas o que eu pedir, usando SEMPRE os nomes atuais do script.
4. Se precisar criar uma variável ou função nova, use o mesmo padrão x?? e me informe o nome escolhido.

TAREFA: [escreva aqui o que você quer que eu arrume no script].
```

## Prompt — corrigir a direção do tiro

```text
Você está recebendo um script Lua (Roblox) com identificadores locais renomeados para tokens curtos (x??). Você NÃO deve trocar os nomes atuais pelos antigos.

PROBLEMA: a direção do tiro não está sendo ajustada corretamente antes de enviar para o servidor. O tiro sai, mas não segue a direção esperada.

PONTOS PARA INVESTIGAR (ponto de partida apenas):
- O mapa de handlers por nome de remoto (`xaz13`) e os handlers que escrevem a direção do tiro. Verifique se os nomes de remoto batem com os do jogo e se os handlers estão sendo chamados.
- A função que escolhe o ponto de destino do tiro.
- A função que ajusta a direção após o cálculo de dispersão/recoil.
- O hook `xoh37.compute` e a função aplicada no RenderStep (`xhl60`).
- Confira se o remoto real do jogo lê o campo de direção e se a ordem dos argumentos confere.

TAREFA:
1. Diagnostique a causa provável de a direção do tiro não ser ajustada.
2. Corrija o código mantendo TODOS os nomes renomeados atuais.
3. Não altere strings, chaves de tabela, propriedades Roblox, APIs nativas nem a ordem das chamadas, a menos que seja estritamente necessário — e nesse caso explique o porquê.
4. Entregue o script corrigido completo e um resumo do que mudou.

REGRAS OBRIGATÓRIAS:
- MANTENHA os nomes x?? exatamente como estão. NUNCA tente adivinhar ou restaurar nomes antigos.
- Se precisar criar variável ou função nova, use o mesmo padrão x?? e me informe o nome escolhido.
```

## Como usar

1. Abra `scripts/fearless_bypass.lua` e copie todo o conteúdo.
2. Cole no ChatGPT junto com o prompt de sua escolha.
3. Ao receber o script de volta, me envie que eu valido (luau-compile, ASCII 0) e publico.

## Observações

- Não publique nem compartilhe o mapa de nomes originais. Mantenha-o só no seu computador.
- Arquivo do executor (mirror): `C:/Users/ydxvxd/AppData/Local/Potassium/workspace/fearless_bypass.lua`.
- Catálogo atualizado em `scripts.json`, `loader.lua` e `index.html`.
