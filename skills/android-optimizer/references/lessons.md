# Lições de falhas reais

Cada item aconteceu no caso real descrito em `docs/estudo-de-caso-moto-g-2014.md`, no repositório da skill.

| Situação | O que deu errado | O que fazer |
|---|---|---|
| Vários aparelhos no USB | O tablet da pessoa apareceu junto com o celular | Use sempre `-s <serial>` e confirme qual é o alvo |
| `find /sdcard` | O caminho é um atalho, e o resultado de 0 arquivos parecia verdadeiro | Use `/storage/emulated/0/` |
| Recuperação depois do desbloqueio | A partição já estava 100% zerada | Salve os dados antes e deixe claro que pode ser tarde demais |
| `pm disable-user` + reinício imediato | As 12 desativações se perderam | Espere 45 s, rode `sync` e confira depois de reiniciar |
| `twrp wipe data` | Formatou também o cache, apagando a ROM enviada, e o TWRP travou | Envie a ROM depois, e reinicie o recovery se ele travar |
| `twrp format data` | Comando desconhecido nessa versão | Confirme comandos no aparelho, com `twrp` e a documentação da versão |
| `speed` em app grande | Travou por RAM | Use `speed-profile` |
| `ro.config.low_ram` | Ficou mais lento | Meça sempre e desfaça |
| `input text` com aspas no PowerShell | Digitou 2 caracteres a mais na senha | Confira o campo sem exibir o conteúdo |
| Benchmark preso ao cabo | Uma queda USB cancelou o teste | Rode com `nohup` no aparelho |
| Câmera no benchmark | O aviso em tela cheia atrapalhou | Evite apps com avisos em tela cheia |
| Máscara de dados com `sed` | Um e-mail apareceu na saída | Não liste contas se não precisar |
| Valor original não anotado | O tempo de tela não pôde ser restaurado com certeza | Anote tudo antes de mudar |
| Driver de Fastboot | `fastboot devices` vazio com aparelho em erro no Windows | Veja o gerenciador de dispositivos e instale o driver do fabricante |
| Sistema novo sem ADB | Parecia falha, mas estava funcionando | Olhe a tela e o tipo de dispositivo USB |
| Windows oferecendo formatar um disco de 0 bytes | O aparelho apareceu como disco vazio | Oriente a recusar |
| Arquivo `.zip` que não abre | Era um 7z com a extensão trocada, não um arquivo danificado | Leia os primeiros bytes antes de concluir |
| Captura de tela durante a medição | Criou uma travada de cerca de 250 ms, que parecia ser do jogo: 58,5 FPS em vez de 59,89 | Capture só depois de medir |
| Vídeo ou menu como teste de emulador | Exigem bem menos que uma cena 3D | Meça uma cena 3D, com a mesma sequência |
| Editar `retroarch.cfg` com o app aberto | O RetroArch regrava o arquivo ao sair | Use `am force-stop`, edite e só depois abra |
| Copiar o núcleo pelo ADB | A pasta do app é privada, e o `run-as` falha | Use o menu "Install or Restore a Core", com o `.so` na pasta de `core_assets_directory` |
| Medir com a tela bloqueada | O app não aparece nas camadas, e o script não encontra nada | Desbloqueie com `input keyevent 82` e confirme o foco |
| `keyevent 82` com a tela já desbloqueada | Abriu a aba de notificações por cima | Tire uma captura antes de tocar na tela |
| Quedas do USB em captura de tela | O PNG chegou cortado e não abriu | Confira se o arquivo termina em `IEND` e tire de novo |
| Carga alta mesmo sem dexopt (TECTOY, load 32–39) | CPU ociosa, mas `com.google.android.gms` com 83% e milhares de falhas de disco (RAM no limite, swap em uso); animações, compilação e teclado não mudaram nada | Olhe `dumpsys cpuinfo` e o swap antes de prometer ganho: o gargalo é memória/serviços Google, não os ajustes comuns. Medir mostrou ganho zero e isso deve ser dito |
| Carga média constante ~25 em MediaTek (TECTOY) | Eram 24 threads de kernel `wdtk-*` (watchdog) em estado D, que contam 1 cada na média; eu a tratei como problema por engano | Não use `load average` como métrica em MediaTek: conte threads em D (`ps -AT -o STAT,NAME \| grep -c ^D`) e use `dumpsys cpuinfo` (%) |
| Perfil clonado/dual apps (usuário 100) | O `com.google.android.gms` do clone usava ~1,46 GB de RAM e um núcleo de CPU, e reiniciar o `gms` do usuário 0 não resolvia | Rode `pm list users`; processos `u100_*` em `dumpsys cpuinfo` indicam perfil clonado. Teste com `am stop-user -f <id>` e só remova (`pm remove-user`) com confirmação, avisando que o armazenamento do clone não é legível por `adb shell` e não entra no backup |
| Restringir app em segundo plano com `am set-standby-bucket <pkg> rare` | iFood caiu só de 12% para 8,5% de CPU: o processo já estava vivo com telas em "recentes" e o bucket só limita jobs/alarmes novos; além disso o Android volta o app a `active` quando ele é aberto | Meça depois. Para cortar de vez use `am force-stop` (o app só volta ao ser aberto; avise que as notificações param) |
| Serviços Meta de fábrica (`com.facebook.appmanager/services/system`) | Rodavam com ~14 jobs agendados mesmo sem o app do Facebook | Podem ser desativados com `pm disable-user`; teste a abertura do Instagram usando a activity real (`cmd package resolve-activity --brief`), não um nome chutado |
| Pedido de "app só ativo quando aberto" | App desativado perde o ícone; `appops RUN_ANY_IN_BACKGROUND deny` não matou o iFood (vivo, ~10% de CPU 2 min depois de sair) e `am set-standby-bucket restricted` virou `rare` no A10 | Diga que o `adb` não faz isso. Na Samsung, use "Apps em suspensão profunda" (Bateria, ajuste manual); sem isso, só `force-stop` manual |
| "Remova tudo da Samsung" | Ao pé da letra levaria tela inicial, teclado e telefone | Trabalhe com lista explícita de pacotes e diga o que entendeu; use `pm uninstall --user 0` (volta com `cmd package install-existing`) |
| Samsung ligado há 39 dias, 2 GB | `system_server` ~111% de CPU e ~950 MB em swap; reinício mais ajustes melhoraram Instagram Lite, iFood e WhatsApp Business, não o WhatsApp | Verifique o `uptime` e reinicie antes de atribuir ganho aos ajustes |
| `awk` em script enviado ao aparelho | Moto G5S (Android 8.1) não tem `awk`: o benchmark saiu `erro erro erro` | Use só `sed`, `grep`, `cut` e `tr` nos scripts do aparelho e valide uma abertura à mão antes de rodar tudo |
| `adb pull` de dezenas de GB | O USB caiu no começo, o aparelho voltou `unauthorized` e os comandos seguintes falharam em silêncio (log com 0 erros visíveis, só 208 MB copiados) | Use `scripts/media-backup.py` (retoma e verifica), deixe a tela ligada no cabo e nunca apague antes do `VERIFICADO` |
| Medir logo após reiniciar | O Android recompila os apps (`BackgroundDexOptService`, wakelock `*dexopt*`): carga 34–43 e aberturas piores, que pareciam regressão | Antes de medir, espere a thread e o wakelock sumirem (`top -H -b -n 1 -p $(pidof system_server)`; `dumpsys power \| grep dexopt`) |
| Abertura de 87 ms | Não era abertura a frio: o app (99) redireciona para outra tela | Trate tempos abaixo de ~150 ms como suspeitos e confira o que ficou em primeiro plano |
| Tela bloqueando durante a medição | Os apps não abriam e o script devolvia `erro` ou travava | Ligue `stay_on_while_plugged_in=3` (anote o original e restaure no fim) |
| App parado na tela de registro/termos | A "abertura" media a tela de EULA, não o uso real | Abra o app uma vez, confirme que está nas conversas, e só então meça |
| `nohup sh script &` no aparelho via `adb shell` | O processo morreu junto com a sessão e a saída ficou vazia | Rode em primeiro plano com `</dev/null` e redirecione a saída no PC |
| `cmd package bg-dexopt-job` | Android 8.1: `SecurityException` (`UPDATE_DEVICE_STATS`), sem efeito | Pule em Android 8.x; só vale a partir do 9 |
| `compile -m speed-profile` em app sem perfil | `Failure: could not be compiled` (Instagram) | Não é erro do aparelho: deixe como está |
| Reiniciar aparelho com bateria morta | Desligou no reinício e voltou só no carregador de parede | Avise antes, use carregador de parede e cabo firme, nunca desconecte durante compilação |
| Perfil do aparelho com nome de outra pessoa | Possível aparelho alheio | Pergunte uma vez de quem é e registre a resposta no log |
| `awk` em script do aparelho | (já listado acima) | Use só `sed`, `grep`, `cut`, `tr` |
| Câmera quebrada e pedido para usar a webcam do PC | Quase todas as ferramentas fazem o inverso; injetar a webcam como câmera do Android exige root e módulo frágil | Pergunte para que serve a câmera: muitas tarefas dá para fazer direto no PC. Não desbloqueie antes de saber |
| Zadig instalou WinUSB e `fastboot devices` seguiu vazio | GUID de interface diferente do que o `fastboot` procura | Ver "Fastboot no Windows sem driver" em unlock-and-recovery.md |
| Desbloqueio apagou o aparelho | A otimização anterior se perdeu e os apps sumiram | Guarde no log a lista exata de pacotes: ela permite reaplicar em minutos |
| `find -exec stat {} +` em pasta com muitos arquivos | A listagem falhou em silêncio e o backup parecia vazio | Use `find -print0 \| xargs -0 -r stat` e trate o erro |

## Câmera

Do caso descrito em `docs/estudo-de-caso-camera-moto-g-2014.md`:

| Situação | O que deu errado | O que fazer |
|---|---|---|
| HDR por hardware do app original | Travou a câmera por mais de 90 s sem gerar foto | Teste cada modo antes de recomendar e deixe desligado o que travar |
| Câmera lenta de 90 e 120 fps no menu | Capturavam uns 30 fps: o adaptador de câmera da ROM anunciava modos inexistentes | Conte quadros contra o tempo real antes de prometer fps |
| Fotos de teste com o celular deitado | A orientação ficou indefinida e as fotos saíram de lado | Teste com o celular de pé ou de lado, apoiado |
| Qualidade JPEG em 100% | O driver ignorou o pedido, e a tabela de compressão ficou igual à do app original | Confira a tabela de quantização da foto antes de dizer que melhorou |
| Primeira vez no modo HDR do Open Camera | Uma explicação na tela recebeu o toque do disparo | Toque em OK e repita o disparo |
| Restore settings do Open Camera | A lista começa com "Parent Folder", e o toque abriu outro arquivo | Leia as posições na tela antes de tocar |
| `grep` simples na saída do `uiautomator` | Textos e posições ficaram desalinhados | Leia nó por nó, juntando `text` e `bounds` do mesmo elemento |
| Visitar o menu de vídeo do app original | O app ficou em modo vídeo, e o toque seguinte iniciou uma gravação | Volte o app ao modo foto e confira o ícone antes de disparar |
| Toque para parar uma gravação | Às vezes não pegou, e o vídeo continuou | Confira se o arquivo terminou (`ffprobe` ou `mp4info.py`) |
| `pkill -f <script>` pelo `adb shell` | Matou o próprio shell, porque o nome estava na linha de comando | Use `pgrep -f 'nom[e]'` e mate pelo PID |
| Bibliotecas de recursos instaladas | Carregaram, mas o driver nunca lia as chaves que ligam o recurso | Rode `camera-libs-scan.py refs` antes de instalar |
| Mudança no driver sem efeito | O processo que carrega o driver (`mediaserver`) guardava a lista antiga | Reinicie também esse processo |
| Desligar Rooted debugging com `input tap` | A opção não mudou | Use `keyevent 20` até a linha e `keyevent 23`, e confira com `service call adbroot_service 2` |
| Testar se o root estava bloqueado rodando `adb root` | Com a opção ainda ligada, o ADB voltou a ser root | Confira com `service call adbroot_service 2`, que só lê |
| Copiar bibliotecas baixadas para o sistema | O Claude Code bloqueou a ação | Não contorne: explique e deixe a pessoa decidir |
| Exposição forçada | A foto continuou com 1/15 s e ISO 1250 no EXIF | Confie no log do driver (`LINECOUNT`) e no brilho medido |

## Windows e PowerShell

- Prefira `cmd /c` ou `adb exec-out` para saída binária, porque o redirecionamento do PowerShell 5.1 pode corrompê-la.
- `2>&1` em comandos nativos pode marcar sucesso como erro no PowerShell 5.1.
- Grave scripts enviados ao aparelho com fim de linha LF, não CRLF.
- Em comandos com `$`, use aspas simples ou escape, e confira o que chegou ao aparelho.

## Comunicação

- "Bloqueado" pode ser entendido como tela travada. Explique "bootloader" antes de usar a palavra.
- A pessoa pode achar que precisa do e-mail antigo. O código da Motorola vai para a conta que ela usar no site, não para a conta registrada no aparelho.
- Diga sempre o que precisa dela, em passos curtos, e o que ela não deve fazer durante a operação.
