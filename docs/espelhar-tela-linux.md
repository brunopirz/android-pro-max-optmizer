# Espelhar a tela do telefone no Linux (tela trincada)

Usa o [scrcpy](https://github.com/Genymobile/scrcpy): a tela do telefone aparece numa janela do PC, controlada por mouse e teclado. Não é emulador e não precisa de root.

## Uso rápido (x86_64)

Ative a depuração USB no telefone, conecte o cabo e rode, na pasta do repositório:

```bash
./tools/espelhar-tela-linux.sh
```

Na primeira vez o script baixa o scrcpy 5.2, confere o SHA-256 e instala em `~/.local/share/scrcpy`. Precisa de `wget`.

## Se não conectar

O script mostra a lista do `adb devices` antes de abrir:

- **`unauthorized`:** aceite "Permitir depuração USB" no telefone. Cada PC pede a própria autorização.
- **`no permissions`** (Debian/Ubuntu): rode os comandos abaixo, saia da sessão, entre de novo e reconecte o cabo.

  ```bash
  sudo apt install android-sdk-platform-tools-common
  sudo usermod -aG plugdev $USER
  ```

- **Lista vazia:** troque o cabo ou a porta USB (alguns cabos só carregam).

## Tela muito danificada

- **Ainda visível em parte:** ligue um mouse ao telefone por um adaptador OTG para ativar a depuração e tocar em "Permitir".
- **Toque morto, mas a imagem aparece:** o modo `--otg` do scrcpy usa o mouse e o teclado do PC como se fossem ligados ao telefone, sem depuração e sem espelhamento.
- **Toques fantasmas** continuam mesmo com a tela apagada.

## Outras opções

- Botão direito do mouse: voltar.
- Sem cabo (mesma rede Wi-Fi), com o cabo conectado na primeira vez: `./tools/espelhar-tela-linux.sh --tcpip`
- Arch: `sudo pacman -S scrcpy`
- Fedora: `sudo dnf copr enable zeno/scrcpy && sudo dnf install scrcpy`
- ARM: é preciso compilar, veja o [guia oficial](https://github.com/Genymobile/scrcpy/blob/master/doc/linux.md).
- O scrcpy dos pacotes `apt` e `snap` é antigo.

Aproveite para fazer backup das fotos enquanto o aparelho ainda responde.

## Ler QR code sem a câmera do telefone (com câmera quebrada)

Se as câmeras do telefone não funcionam, o [ZBar](https://github.com/mchehab/zbar) lê o QR code pela **webcam do notebook**, e você cola o conteúdo no telefone pela janela do scrcpy.

```bash
# Debian/Ubuntu (X11)
sudo apt install zbar-tools xclip

# Wayland: troque xclip por wl-clipboard (comando wl-copy)
sudo apt install zbar-tools wl-clipboard
```

Uso:

```bash
# X11
zbarcam --raw -1 | xclip -selection clipboard

# Wayland
zbarcam --raw -1 | wl-copy
```

Mostre o QR code à webcam. Assim que for lido, clique no campo de texto dentro da janela do scrcpy e cole com `Ctrl+V`.

Serve para Pix, links, senhas de Wi-Fi e qualquer texto que o QR carregue. **Não serve** quando o próprio app precisa enxergar o código com a câmera dele (ex.: login do WhatsApp Web, pareamento de alguns apps) — nesses casos, use outro celular com câmera.

Para usar a webcam **dentro de um app** do telefone, veja [webcam-como-camera-linux.md](webcam-como-camera-linux.md) (exige root).

Para **reconhecimento facial** (desbloqueio, verificação de identidade em apps de banco, gov.br, 99 etc.) não há um substituto recomendado aqui: injetar a webcam do PC como câmera do celular é a mesma técnica usada para burlar verificação de identidade (liveness detection) e pode levar ao bloqueio da conta por suspeita de fraude, mesmo sendo você mesmo. As alternativas seguras são usar outro celular com câmera, falar com o suporte do app sobre verificação alternativa, ou trocar a câmera do aparelho.
