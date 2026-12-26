# Aparelhos já vistos (referência, confirme sempre com o diagnóstico)

## Moto G 5S (`montana`)
- Android 8.1 (OPPS28), patch 2019-08, Snapdragon 430, 8 núcleos a 1,4 GHz, **1,9 GB de RAM**, 25 GB.
- Shell **sem `awk`**.
- Bootloader desbloqueável pelo site oficial da Motorola (XT1792 testado, sem root depois). O Android 8.1 original iniciou normalmente; o desbloqueio apaga os dados e desfaz a otimização.
- LineageOS oficial encerrado (última versão 18.1); conferir de novo antes de recomendar ROM.
- `bg-dexopt-job` falha (permissão). `top -n 1 -m N` não aceita `-b`.
- Bloatware Motorola/Lenovo/operadora reversível com `pm disable-user` (42 pacotes desativados sem problemas). Manter: telefone, Play Store/Services, WebView, Chrome, câmera, NFC, qualcomm, serviços de rádio.
- Resultado medido: 99 de ~12,6 s para ~5 s; Instagram Lite ~14% mais rápido; Configurações sem mudança.
- Bateria morta: só funciona ligado ao cabo. Um reinício chegou a desligá-lo.

## TECTOY 5029Y (`TokyoPro`, fabricante TCL)
- Android 10, patch 2022-12, MediaTek MT6762, 8 núcleos, **3,9 GB de RAM**, 110 GB.
- Bootloader **bloqueado**. Shell com `sed`, `top -H -b` funcionando.
- A carga média de ~25 **é artefato** (24 threads `wdtk-*` em estado D): ignore. O problema real era um **perfil clonado (usuário 100, WhatsApp clonado)** cujo `gms` usava ~1,46 GB de RAM e 1 núcleo; ao removê-lo, a CPU do `gms` sumiu e a memória disponível subiu ~150 MB.
- Depois de um reinício o dexopt precisa terminar antes de medir.
- Teclados: SwiftKey (padrão) e Gboard (desativado).
- Serviços Meta de fábrica (`com.facebook.appmanager`, `services`, `system`) desativados sem afetar o Instagram. OneDrive removido. Perfil clonado (usuário 100) removido.
- iFood: maior consumo contínuo de CPU (~12%) e bateria (217 mAh no período). Nível 1 (`rare`) rendeu pouco; `force-stop` zerou a CPU.
- Ranking de RAM antes da limpeza: Instagram ~420 MB, WhatsApp ~230, WhatsApp Business ~210, Spotify ~170, app Google ~320 (3 processos).

## Samsung Galaxy A10 (`SM-A105M`)
- Android 11, patch 2023-01 (o sistema informa que está atualizado), 8 núcleos (até 1,56 GHz), ~1,7 GB de RAM útil, 24 GB. Bootloader bloqueado.
- Removidos para o usuário sem problema aparente: OneDrive, YouTube, Meet, Samsung themestore/Galaxy Store/Bixby settings/Quick Share/Link to Windows/Digital Wellbeing, Opera Max, protetores de tela. Sem a Galaxy Store, apps Samsung deixam de atualizar.
- `max_cached_processes=12` aceito (`CUR_MAX_CACHED_PROCESSES=12`).
- Medido (mediana, ms): Instagram Lite 1742 para 803, iFood 5651 para 4057, WhatsApp Business 860 para 646; WhatsApp sem ganho. A referência tinha 39 dias de uptime, então parte é do reinício.
- Gargalo: memória.
