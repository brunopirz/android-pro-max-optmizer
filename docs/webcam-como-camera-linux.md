# Usar a webcam do notebook como câmera do telefone (Linux)

Para telefone **seu**, com a câmera quebrada. Um módulo instalado no telefone troca a imagem da câmera, dentro dos apps que você escolher, pela webcam do notebook. O [scrcpy](espelhar-tela-linux.md) serve para ver e controlar o telefone pelo PC; ele não envia a webcam.

> **Estado deste guia:** montado a partir da documentação dos projetos, **ainda não testado em aparelho**. Pode não funcionar no seu modelo, principalmente se o Android não conseguir abrir a câmera física.

## Antes de começar

- **Primeiro veja se precisa disso.** QR code, videochamada e envio de foto costumam dar para resolver direto no notebook, sem root.
- **Não use para verificação de identidade** (selfie ou prova de vida de banco, gov.br, apps de entrega e transporte). É a técnica usada em fraude e pode bloquear sua conta.
- **Exige bootloader desbloqueado e root.** Desbloquear apaga o telefone e pode encerrar a garantia. Desbloqueado **não** é o mesmo que ter root.
- Apps de banco e de trabalho podem recusar um aparelho com root.

## Qual módulo escolher

| | [CamSwap](https://github.com/zensu357/Android-CamSwap-OpenSource) | [android_virtual_cam](https://github.com/w2016561536/android_virtual_cam) |
|---|---|---|
| Imagem | Webcam ao vivo (RTSP), vídeo ou foto | Só arquivo de vídeo ou foto |
| Android | 8.0 ou mais novo | 5.0 ou mais novo |
| Última versão | v2.8 (agosto de 2026) | 4.4 (março de 2022) |
| Licença | GPL-3.0 | MIT |
| Escolha se | quer a imagem ao vivo | uma imagem gravada basta |

Instale **um só**, para os dois não interceptarem a mesma câmera. Baixe apenas das páginas de *Releases* acima. O código deles não foi auditado aqui.

## 1. Preparar o PC

```bash
# Debian/Ubuntu
sudo apt install adb fastboot ffmpeg v4l-utils
```

Para o espelhamento, na pasta do repositório: `./tools/espelhar-tela-linux.sh`.

## 2. Root com Magisk

Se o app Magisk já mostra o root instalado, pule para o passo 3.

1. Instale o APK do [Magisk](https://github.com/topjohnwu/Magisk/releases/latest), única fonte oficial: `adb install Magisk-v*.apk`.
2. Consiga a imagem `boot.img` **exata** do sistema que está no telefone. Imagem de outra versão pode impedir o aparelho de ligar. Duas formas:
   - do firmware oficial da mesma versão (`adb shell getprop ro.build.fingerprint`);
   - do próprio aparelho, iniciando um recovery [TWRP](https://twrp.me/Devices/) do modelo **sem gravar** e copiando a partição (o caminho vale para muitos aparelhos, confirme no seu):

     ```bash
     adb reboot bootloader
     fastboot boot twrp.img
     adb shell dd if=/dev/block/bootdevice/by-name/boot of=/tmp/boot.img
     adb pull /tmp/boot.img boot-original.img
     adb reboot
     ```
3. **Guarde `boot-original.img` no PC.** É o caminho de volta: `fastboot flash boot boot-original.img`.
4. `adb push boot-original.img /sdcard/Download/`, abra o Magisk, toque em **Install → Patch firmware / image** e escolha o arquivo. Se o Magisk indicar **Ramdisk: No**, pare e siga "Magisk in Recovery" no [guia oficial](https://topjohnwu.github.io/Magisk/install.html).
5. Copie o resultado e grave:

   ```bash
   adb shell ls /sdcard/Download/
   adb pull /sdcard/Download/magisk_patched-XXXX.img
   adb reboot bootloader
   fastboot flash boot magisk_patched-XXXX.img
   fastboot reboot
   ```
6. Abra o Magisk, aceite a correção de ambiente se pedir e ligue **Zygisk** nas configurações. Reinicie.

## 3. Framework Xposed

Os dois módulos precisam dele. Use o [Vector](https://github.com/JingMatrix/Vector/releases/latest) (sucessor do LSPosed do mesmo autor), que declara suporte do Android 8.1 em diante:

1. Baixe o `Vector-*-Release.zip` e envie: `adb push Vector-*-Release.zip /sdcard/Download/`.
2. No Magisk, **Modules → Install from storage**, e reinicie.
3. Abra o gerenciador pela notificação do sistema.

## Opção A: CamSwap (webcam ao vivo)

**Instalação.** Veja a arquitetura com `adb shell getprop ro.product.cpu.abi` e baixe o APK correspondente (`arm64-v8a` ou `armeabi-v7a`):

```bash
adb install app-armeabi-v7a-release.apk
```

No Vector, ative o módulo, marque **apenas** os apps que vão usar a webcam e feche-os à força.

**Servidor de vídeo no PC.** Baixe o [MediaMTX](https://github.com/bluenviron/mediamtx/releases/latest) para Linux e substitua o `mediamtx.yml` por este, que só aceita conexões do próprio PC:

```yaml
rtspAddress: 127.0.0.1:8554
rtspTransports: [tcp]
rtmp: false
hls: false
webrtc: false
srt: false
moq: false
paths:
  webcam:
```

**Transmitir** (três terminais):

```bash
# 1: servidor
./mediamtx mediamtx.yml

# 2: webcam (confira o dispositivo com: v4l2-ctl --list-devices)
ffmpeg -f v4l2 -framerate 30 -video_size 1280x720 -i /dev/video0 \
  -c:v libx264 -preset ultrafast -tune zerolatency -pix_fmt yuv420p \
  -f rtsp -rtsp_transport tcp rtsp://127.0.0.1:8554/webcam

# 3: leva a porta até o telefone pelo cabo e abre o espelhamento
adb reverse tcp:8554 tcp:8554
./tools/espelhar-tela-linux.sh
```

**No CamSwap**, pela janela do scrcpy, escolha a fonte **stream** (rede), use o endereço `rtsp://127.0.0.1:8554/webcam` e o transporte **TCP**. Abra o app de destino.

Pelo cabo, a imagem não fica exposta na rede. O `adb reverse` precisa ser refeito se o cabo for desconectado.

## Opção B: android_virtual_cam (vídeo ou foto gravados)

**Instalação.** `adb install app-release.apk`, ative no Vector, marque o app de destino, permita a ele o acesso ao armazenamento e feche-o à força.

**Descobrir a resolução.** Abra a câmera dentro do app: um aviso mostra largura e altura. Use esses valores abaixo.

```bash
# vídeo de 10 segundos pela webcam
ffmpeg -f v4l2 -i /dev/video0 -t 10 -vf scale=LARGURA:ALTURA -pix_fmt yuv420p virtual.mp4
adb shell mkdir -p /sdcard/DCIM/Camera1
adb push virtual.mp4 /sdcard/DCIM/Camera1/virtual.mp4
```

Se ao **tirar foto** o app mostrar o aviso de foto com outra resolução:

```bash
ffmpeg -f v4l2 -i /dev/video0 -frames:v 1 -vf scale=LARGURA:ALTURA 1000.bmp
adb push 1000.bmp /sdcard/DCIM/Camera1/1000.bmp
```

Se o app avisar que usa a pasta privada, envie para `/sdcard/Android/data/<pacote>/files/Camera1/`. Câmera frontal costuma pedir o vídeo virado: acrescente `,hflip,transpose=1` ao `-vf`.

## Se não funcionar

- **Nada muda:** confira se o módulo está ativo, se o app está marcado no Vector e feche-o à força.
- **Tela preta no CamSwap:** teste o stream no PC com `ffplay -rtsp_transport tcp rtsp://127.0.0.1:8554/webcam` e refaça o `adb reverse`.
- **Câmera não abre:** o módulo pode não contornar um defeito de hardware.
- **Telefone não liga depois do root:** entre no fastboot (volume baixo + ligar, na maioria) e grave `boot-original.img`.

## Desfazer

Remova o módulo, desinstale o APK e, no Magisk, **Uninstall → Restore images**. Ou grave a imagem original: `fastboot flash boot boot-original.img`. Não bloqueie o bootloader com o sistema modificado.
