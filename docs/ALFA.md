# Life Craft 0.0.55 — candidata a alfa
Ainda não é uma versão alfa validada no cliente. O teste automatizado do servidor não substitui a inspeção visual e os controles.

## Instalar no Windows
1. Instale o Luanti 5.16.1 (motor separado) e abra-o uma vez. Feche o Luanti antes de instalar.
2. Baixe o ZIP da main ou o artefato Life-Craft-Windows-candidate da automacao Windows, quando aprovado. Extraia todos os arquivos.
3. Execute `install.bat` e informe a pasta de dados do Luanti, aquela que contem `games` e/ou `worlds`. Em uma instalacao portatil, informe a pasta principal do Luanti. Confirme o destino.
4. Abra Luanti, selecione Life Craft e crie um mundo novo para testar.
5. Para atualizar, feche Luanti, execute `update.bat` e confirme o mesmo diretorio. O atualizador baixa a main do repositorio oficial. Uma instalacao anterior fica guardada em `lifecraft-backups`, fora de `games`. A pasta `worlds` nunca e substituida pelo script. Faca tambem um backup separado dos seus mundos antes de testar uma nova versao.
6. Os arquivos BAT executam o PowerShell com politica de execucao restrita ao processo. Nenhuma configuracao global e modificada. Caso prefira, instale manualmente copiando `game.conf`, `minetest.conf` e `mods` para `games/lifecraft`.

A distribuicao e uma candidata a alfa, nao um executavel independente. A instalacao/atualizacao e testada em um diretorio temporario no Windows CI. O cliente grafico e o download real do atualizador ainda exigem teste manual.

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

## Resultado confirmado de 0.0.35
O Luanti 5.16.1 concluiu 295 verificacoes na primeira abertura e 272 na reabertura, conforme a [execucao de integracao](https://github.com/SrTristeSad/Life-Craft/actions/runs/49163439187). Os testes de logica tambem passaram. Isso confirma o servidor e os cenarios de teste, nao a renderizacao ou a jogabilidade completa.

## Interacao agricola e descanso
- A casa inicial inclui uma cama fixa. Clique com o botao direito e confirme para avancar o dia; /sleep continua disponivel. A cama fabricavel usa a mesma confirmacao. A cama inicial e instalada em casas antigas apenas quando o local especifico estiver livre.
- Aponte para uma cultura para ver dias de crescimento restantes, irrigacao e fertilizante. Culturas vivas nao podem ser destruidas por escavacao normal; use a foice segurando a tecla de agachar para removelas intencionalmente. Culturas murchas podem ser limpas com a foice sem agachar. O solo com uma cultura nao pode ser escavado. A colheita continua com o botao direito.
- Todos os tres workflows de 0.0.36 passaram, incluindo o teste do instalador no Windows. A nova versao ainda requer validacao no cliente grafico.

## Rotinas da cidade
Os cinco moradores agora alternam passeios em dias pares e impares, antecipam o deslocamento para o trabalho e permanecem em locais internos durante o mau tempo. Festivais e horarios comerciais continuam iguais. O painel Social mostra a atividade e a posicao atual dos conhecidos quando carregados, ou o destino previsto pela rotina. Rotas urbanas usam A* em uma grade de quatro vizinhos e respeitam os edificios, decoracao e obstaculos carregados; nao atravessam blocos descarregados. A conversa interrompe a caminhada temporariamente. As rotas e criacao de entidades sao testadas no servidor; a animacao e a movimentacao observada em jogo ainda exigem validacao do cliente.

## Animacoes e encontros dos moradores
Os cinco modelos OBJ originais sao preservados como fonte editavel e convertidos em B3D articulado, com animacoes de descanso, caminhada, trabalho e conversa. Os movimentos de trabalho variam por profissao. Moradores presentes e em lazer podem conversar por cinco segundos se estiverem proximos e sem parede entre eles; cada dupla registra no maximo um encontro por dia. Conversar com o jogador tem prioridade. Nao ha economia autonoma nem mudanca de amizade por esses encontros. A renderizacao e a movimentacao devem ser verificadas no cliente. Todos os tres workflows da versao 0.0.38 passaram.

## Interiores dos estabelecimentos
Cinco estabelecimentos recebem 27 objetos fixos de mobiliario em 16 tipos: prateleiras, caixas, forja, bigorna, suportes de ferramentas, maca, armario medico, mesa, cadeiras, fogao, despensa, bancada e luminarias. As coordenadas de trabalho nao mudam; os NPCs voltam-se para suas estacoes ao iniciar o trabalho. A bigorna, o fogao da pousada e a bancada de carpintaria abrem os servicos existentes, mantendo distancias e horarios. O mobiliario novo e instalado em casas antigas somente se o piso e os espacos estiverem livres e desprotegidos. Testes verificam rotas, acesso a balcoes e migracao. Os workflows da versao 0.0.39 passaram; o aspecto final ainda precisa ser conferido no cliente.

## Residencias e iluminacao noturna
Os cinco moradores receberam 22 novos objetos residenciais (camas, armarios, estantes, bau decorativo, mesas, cadeiras e luminarias) nas duas casas e nos alojamentos existentes da clinica, pousada e carpintaria. Os leitos dos moradores nao permitem avancar o dia; as regras de descanso do jogador permanecem iguais. O mobiliario usa o mesmo sistema de migracao segura e rotas da cidade. Oito novos postes complementam os quatro da praca. Os postes acendem das 18h as 6h30; as luminarias residenciais, das 17h as 7h. Luminarias comerciais continuam acesas. As variantes acesa/apagada mantem a mesma geometria e nao alteram o inventario. O motor testa as trocas, mas a aparencia em tela e a ambientacao sonora ainda nao foram validadas. Todos os tres workflows de 0.0.40 passaram.

## Audio
O jogo inclui dez efeitos originais sintetizados em Ogg Vorbis mono: passos suaves e duros, madeira, metal, agua, passaros, insetos, chuva, galinha e vaca. Passos dependem de deslocamento e piso; sons de ferramentas sao acionados por acoes bem-sucedidas. Chuva em loop e sons ambientes dependem da regiao, clima e horario. Animais carregados e ferreiro/carpinteira em trabalho podem emitir sons nas proximidades. Use `/audio effects 80`, `/audio ambience 60`, `/audio mute` ou `/audio reset`; preferencias individuais sao salvas. Sons de outros animais e musica original ainda nao foram adicionados. O audio e sintetico, nao gravacoes reais. A reproducao e o balanceamento auditivo precisam de teste no cliente.

## Festivais da cidade
As quatro datas e contribuicoes originais permanecem. Durante o evento, das 10h as 18h, a praca recebe duas barracas e duas bandeiras com cores sazonais. Os objetos temporarios nao substituem espacos ocupados ou protegidos; a limpeza remove somente as decoracoes geradas pelo evento. No calendario, abra Festival perto do quadro de avisos para participar do desafio opcional: selecao de sementes, cozinha de piquenique, avaliacao da colheita ou conhecimentos de pesca. Cada desafio tem tres perguntas, uma resposta por rodada, progresso salvo e premio de 0/25/50/100 G por 0/1/2/3 acertos. O premio pode ser resgatado uma vez no dia do evento, durante seu horario, e e independente da contribuicao original. Nao ha novos itens nem mudancas nos precos. A apresentacao grafica e os controles ainda precisam ser testados no cliente.

## Exploracao
Abra o diario pelo mapa regional ou `/explore`. Seis esconderijos de superficie contem baus e pares de pedras antigas nas regioes de campo, floresta oeste/norte, margem do lago, praia e montanha. Pistas nao revelam coordenadas antes de descobrir o bau. Cada jogador pode resgatar o conteudo uma vez por esconderijo, recebendo materiais, 100 a 250 G e 20 XP de coleta. O bau permanece para outros jogadores. Se nao houver espaco, a descoberta fica registrada, mas nenhuma recompensa e entregue ate liberar espaco. Os pontos sao deterministicos e inseridos em mundos existentes apenas sobre terreno original livre. Nao foram criadas novas cavernas ou regioes subterraneas. Todos os tres workflows da 0.0.43 passaram.

## Ruinas e gruta
A ruina de pedra nos campos e a gruta na encosta leste da montanha sao dois novos pontos de interesse com tesouros unicos. A gruta possui entrada fisica, corredor de tres blocos de largura e tres de altura, degraus de um bloco e camara de 7 x 6 blocos com teto natural e cristais luminosos. Entre e saia pelo mesmo caminho, subindo os degraus. Nao ha teletransporte nem inimigos novos. Os dois tesouros somam 460 G, materiais e 40 XP de coleta; artefatos e gemas sao registrados no museu. O diario tem duas paginas, mantendo as seis descobertas anteriores. **Use um mundo novo para testar a geometria completa.** A nova geracao nao escava blocos de mapa ja existentes e nao ha migracao automatica da ruina ou da gruta em areas antigas. Em um mundo parcialmente explorado, a geometria pode ficar incompleta na fronteira entre blocos antigos e novos. Faca backup antes de atualizar. Os tres workflows da 0.0.44 passaram.

## Regressao de persistencia (0.0.45)
Os testes Lua e Windows passaram e a primeira abertura do motor concluiu 790 verificacoes. Na segunda abertura, a verificacao dos baus e da gruta passou, mas a comparacao do saldo da fazenda falhou. O teste agora recarrega explicitamente os blocos ja gerados antes de acessar os metadados e compara os campos brutos da conta salva, antes de chamar o codigo que poderia inicializar uma nova conta. Nenhum formato de save ou valor de recompensa mudou. A nova execucao precisa confirmar a correcao; a falha anterior nao comprova perda de saves de jogadores reais.

## Fauna selvagem
Coelhos nos campos, cervos nas florestas e raposas em campos/florestas, com habitats deterministicos e populacao ativa limitada a 12 entidades. Os animais alternam descanso, caminhada e fuga conforme proximidade, horario e clima. As raposas aparecem principalmente ao anoitecer e de madrugada. Agache-se e olhe para um animal a ate 12 blocos, sem obstaculos, para registrar sua primeira observacao. Abra `/wildlife` ou o botao Wildlife do diario de exploracao. Nao ha caca, combate, reproducao ou recompensas monetarias; os animais nao destroem plantacoes. Os modelos B3D originais incluem animacoes de descanso, caminhada e corrida, mas a reproducao visual e o deslocamento precisam de teste no cliente. A geracao de habitats nao modifica o terreno antigo.

## Vegetacao natural
Campos, florestas, margem do lago e praia recebem seis tipos decorativos com quatro variantes sazonais. A cobertura usa sprites cruzados originais e nao gera materiais, nao bloqueia a caminhada e pode ser removida com a foice. A geracao ocorre apenas em blocos novos, preservando locais de coleta, arvores e pontos de exploracao. A fauna pode atravessar essa vegetacao, mantem estados de alerta mais estaveis e procura um pequeno desvio quando nao existe rota direta de fuga. A simulacao nao inclui caca ou reproducao. Os testes Lua e Windows da 0.0.47 passaram; o teste de iluminacao no motor falhou. A nova execucao recarrega os blocos antes de verificar luminarias e outros objetos. A correcao precisa ser confirmada pelo GitHub Actions. Cliente grafico ainda nao validado.

## Construcao livre da fazenda
Abra `/build` ou a aba Building de Crafting. Dez novas pecas permitem construir paredes, pisos, pilares, janelas vazadas, telhados, escadas, portoes, luminarias externas e caminhos de madeira. Use os materiais existentes; a colocacao exige uma celula vazia e terreno natural ou peca estrutural propria adjacente. Alturas de 9 a 18; areas reservadas da carpintaria, pastagens, acessos da casa e pontos de servico permanecem protegidos contra essas novas pecas. O proprietario pode desmontar as pecas, abrir/fechar o portao e decorar pisos proprios com moveis (exceto camas). Nao ha gravidade estrutural nem reconhecimento de edificios personalizados como galinheiro, celeiro ou estabulo oficial. A versao 0.0.48 passou 945 verificacoes no mundo novo e 902 na reabertura, alem dos testes Lua e Windows. O aspecto e a experiencia de construcao no cliente ainda precisam de validacao.

## Previa de construcao e rotacao
Segure uma peca modular para ver o alvo de colocacao: moldura verde/vermelha, quantidade, orientacao e motivo do bloqueio. A previa indica a celula, nao reproduz o modelo completo e nao consome materiais. Agachar + Aux1 (normalmente Shift + E) ou `/rotate` gira 90 graus; `/rotate 0`, `/rotate 90`, `/rotate 180`, `/rotate 270` fixam o angulo e `/rotate auto` retorna a orientacao automatica. `/buildpreview off` desliga e `/buildpreview on` reativa. Preferencias sao salvas. Colocacao revalida todas as restricoes no clique. A previa usa a linha de visao do personagem e pode divergir da camera em terceira pessoa. Verifique a aparencia e os controles no cliente. Os tres workflows da 0.0.49 passaram (1008 verificacoes no mundo novo e 946 na reabertura).

## Telhados e acabamentos
Tres novas pecas: telhado inclinado, cumeeira e meia parede de madeira. Os telhados usam modelos OBJ originais com superficies inclinadas e colisao aproximada em degraus. Fabricar 8 kits de acabamento custa 1 madeira, 2 fibras e 1 pedra. Use `/finish natural`, `/finish light`, `/finish dark`, `/finish sage` ou `/finish slate` e aplique o kit numa peca sua. Cada mudanca de acabamento consome um kit; repetir a mesma cor nao consome. As 12 pecas elegiveis (exceto luminaria externa) preservam textura de material, orientacao, dono e metadados. Portoes mantem a cor ao abrir/fechar. Desmontar retorna a peca original sem recuperar o acabamento. As construcoes antigas nao precisam de migracao. Os modelos, as colisoes e a interface precisam ser verificados no cliente grafico.

## Jardim e decoracao externa
Abra `/garden` ou a aba Garden no menu de fabricacao. Seis novos modelos 3D originais: vaso de terracota, jardineira de madeira, cerca viva, banco, cerca ornamental de ferro e bebedouro decorativo para passaros. Vasos, jardineiras e cercas vivas mudam de paleta conforme a estacao. O inverno usa cores claras e folhagem dessaturada, nao uma simulacao de neve acumulada. A decoracao exige grama natural ou piso proprio, usa a previa e a rotacao existentes, respeita areas reservadas e nao funciona como suporte estrutural. Nenhum plantio produtivo, recompensa, rega ou acabamento de pintura adicional foi introduzido. O banco e o bebedouro nao possuem interacao especial. A 0.0.51 passou todos os tres workflows (1060 + 973 verificacoes no motor). A aparencia dos novos modelos deve ser conferida no cliente grafico.

## Descanso e aves no jardim
Clique com o botao direito em seu banco para sentar e recuperar 3 de energia a cada 2 segundos reais, limitado a 30 por dia do jogo, compartilhados entre todos os bancos. Mova-se, pule, agache-se ou clique novamente para levantar; deixe espaco livre ao lado do banco. A pose reutiliza a animacao de montaria, ainda nao e uma animacao dedicada de sentar. O limite e salvo, a ocupacao nao. Bebedouros recebem pequenas aves decorativas em dias claros entre 06h e 18h, se houver espaco e jogadores proximos. Elas pousam por alguns segundos, emitem o som ambiente de passaro e saem para cima quando assustadas ou ao fim da visita. No maximo seis aves ativas e uma por bebedouro. Nao produzem itens. A 0.0.52 passou 2124 verificacoes no motor e os tres workflows. Animacao, controles e som precisam de teste no cliente.

## Animacoes do personagem
O modelo original tem agora oito ossos articulados e 160 quadros, com joelhos, pose propria para sentar e animacoes para carregar objetos parado ou andando. Recursos selecionados (madeira, pedra, fibras, ervas, carvao, madeira nobre, macas e colheitas) aparecem nas maos sem criar itens adicionais. Acoes bem-sucedidas de ferramentas acionam gestos breves; nao se repetem apenas por segurar o botao. Dormir continua mudando o dia imediatamente e ganha uma transicao visual de 1,2 segundo. Ainda nao ha pose deitada na cama. A 0.0.53 passou 2172 verificacoes no motor e os tres workflows. As poses, encaixes e controles precisam ser avaliados no cliente.

## Visual das plantacoes
As oito culturas possuem quatro modelos 3D de crescimento cada; plantas secas e macieiras tambem receberam modelos proprios (36 malhas originais no total). Produtos usam icones 24 x 24 com pequenos selos prata/ouro; sementes usam embalagens identificadas por cor. Nomes internos dos blocos e metadados nao mudaram: plantacoes antigas recebem o novo visual automaticamente. Frutos e tuberculos visiveis sao estilizados, sem mudar a forma de colher. Regras de crescimento, rega, estufa, qualidade, precos, experiencia e producao permanecem iguais. A 0.0.54 passou os tres workflows (1149 + 1035 verificacoes). Verifique a aparencia e selecao das plantas no cliente grafico.
