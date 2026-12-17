# Aparelhos já vistos (referência, confirme sempre com o diagnóstico)

## Moto G 5S (`montana`)
- Android 8.1 (OPPS28), patch 2019-08, Snapdragon 430, 8 núcleos a 1,4 GHz, **1,9 GB de RAM**, 25 GB.
- Bootloader **bloqueado**. Shell **sem `awk`**.
- `bg-dexopt-job` falha (permissão). `top -n 1 -m N` não aceita `-b`.
- Bloatware Motorola/Lenovo/operadora reversível com `pm disable-user` (42 pacotes desativados sem problemas). Manter: telefone, Play Store/Services, WebView, Chrome, câmera, NFC, qualcomm, serviços de rádio.
- Resultado medido: 99 de ~12,6 s para ~5 s; Instagram Lite ~14% mais rápido; Configurações sem mudança.
- Bateria morta: só funciona ligado ao cabo. Um reinício chegou a desligá-lo.

## TECTOY 5029Y (`TokyoPro`, fabricante TCL)
- Android 10, patch 2022-12, MediaTek MT6762, 8 núcleos, **3,9 GB de RAM**, 110 GB.
- Bootloader **bloqueado**. Shell com `sed`, `top -H -b` funcionando.
- Chegou com carga ~25 constante e `system_server` em ~109% de CPU (dexopt e pouca RAM livre). Reiniciar sozinho não resolveu; esperar o dexopt terminar antes de medir.
- Teclados: SwiftKey (padrão) e Gboard (desativado).
