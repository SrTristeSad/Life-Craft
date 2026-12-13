# Life Craft 0.0.35 — candidata a alfa
Ainda não é uma versão alfa validada no cliente. O teste automatizado do servidor não substitui a inspeção visual e os controles.

## Instalar no Windows
1. Instale Luanti (recomendado 5.16.1 ou versão estável compatível).
2. Baixe o ZIP da main e extraia seu conteúdo em uma pasta chamada `lifecraft` dentro de `games` no diretório de dados do Luanti. Na versão portátil, use a pasta `games` ao lado de `bin`. A pasta final precisa conter `game.conf` e `mods`, sem uma pasta ZIP duplicada por dentro.
3. Abra o Luanti, selecione Life Craft, crie um mundo novo e inicie em modo individual.
4. Antes de atualizar uma instalação existente, feche o jogo e faça backup do mundo. Substitua somente os arquivos do jogo, nunca a pasta `worlds`. Terreno gerado em versões anteriores pode não conter todas as estruturas.

## Checklist manual obrigatório para a alfa
- [ ] Abrir um mundo novo, entrar, sair e reabrir sem erros Lua.
- [ ] Verificar modelo do jogador, câmera F7, /camera, animações e alinhamento de cada ferramenta.
- [ ] Plantar, regar e colher; dormir dentro da casa; vender por remessa; confirmar saldo e energia após reabrir.
- [ ] Abrir inventário, mapa, calendário, habilidades, loja, carpintaria e museu em 1280x720 e 1920x1080.
- [ ] Caminhar da fazenda até a cidade; confirmar que moradores aparecem e chegam aos destinos.
- [ ] Pescar no lago e no mar, instalar armadilha e coletar no dia seguinte.
- [ ] Visitar mina 1, lutar, minerar, descer, retornar à superfície; testar elevador nos níveis desbloqueados.
- [ ] Construir abrigo, comprar animal, alimentar e recolher produto; testar máquinas e estufa.
- [ ] Testar transporte, montagem e desmontagem do cavalo sem atravessar paredes.
- [ ] Reabrir um save anterior em cópia separada, conferir progresso e inventário.
- [ ] Registrar FPS, erros em debug.txt e passos para reproduzir qualquer problema.

## Teste automatizado de execução
No Linux com Docker, rode `bash tools/smoke.sh`. Usa a imagem oficial Luanti 5.16.1 e um mundo temporário, verifica registro de receitas/itens, geração de terreno e estações, minas 1/5/10/15, raycast na água e um ciclo real de cultivo e economia com callbacks Lua e inventário destacado. O mod de teste não integra o jogo normal. O GitHub Actions publica o log; o marcador LIFECRAFT_SMOKE_PASS indica conclusão. Não é teste de cliente gráfico nem simulação de jogador de rede.

## Primeiros passos
Abra Guide no inventário ou use `/guide`. O guia registra oito ações reais, do preparo do solo à compra de sementes. Não bloqueia conteúdo, não altera a economia e permite desativar notificações. Saves antigos podem utilizá-lo sem reiniciar o progresso; ações anteriores à introdução do guia não são inferidas.

## Verificação de persistência
O teste do motor abre o mesmo mundo temporário duas vezes. A segunda inicialização confere o dia, saldo, experiência, marcos do guia, estado da plantação e o registro da remessa. Os dois marcadores obrigatórios são LIFECRAFT_SMOKE_PASS e LIFECRAFT_SMOKE_PERSISTENCE_PASS. A conta e os marcos são testados com metadados de nó e inventário destacado, não com uma sessão real de jogador; ainda é necessário verificar saves de jogadores no cliente. Cancelamentos transitórios de geração são repetidos com limite, mas erros do motor e diferenças de blocos continuam falhando.
