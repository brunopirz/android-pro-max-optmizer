# Espelhar a tela do telefone no macOS (tela trincada)

Usa o [scrcpy](https://github.com/Genymobile/scrcpy): a tela do telefone aparece numa janela do Mac, controlada por mouse e teclado. Não é emulador e não precisa de root.

## Instalar

Com [Homebrew](https://brew.sh):

```bash
brew install scrcpy
brew install --cask android-platform-tools   # traz o adb, se ainda não tiver
```

Com [MacPorts](https://www.macports.org) (já configura o `adb`):

```bash
sudo port install scrcpy
```

Sem gerenciador de pacotes: baixe o `.tar.gz` da última versão em [Releases](https://github.com/Genymobile/scrcpy/releases) — `scrcpy-macos-aarch64-v5.2.tar.gz` para Mac com chip Apple (M1/M2/M3/M4) ou `scrcpy-macos-x86_64-v5.2.tar.gz` para Mac com Intel — e extraia.

## Usar

Ative a depuração USB no telefone, conecte o cabo e rode:

```bash
scrcpy --stay-awake --turn-screen-off
```

- `--turn-screen-off` apaga a tela do telefone e mantém a imagem no Mac.
- `--stay-awake` impede que ele durma enquanto está no cabo.
- Botão direito do mouse: voltar.
- Sem cabo (mesma rede Wi-Fi), com o cabo conectado na primeira vez: `scrcpy --tcpip`

## Se não conectar

```bash
adb devices
```

- **`unauthorized`:** aceite "Permitir depuração USB" no telefone. Cada computador pede a própria autorização.
- **Lista vazia:** troque o cabo ou a porta USB (alguns cabos só carregam, e alguns hubs USB-C do Mac dão problema com ADB).

## Tela muito danificada

- **Ainda visível em parte:** ligue um mouse ao telefone por um adaptador OTG para ativar a depuração e tocar em "Permitir".
- **Toque morto, mas a imagem aparece:** o modo `scrcpy --otg` usa o mouse e o teclado do Mac como se fossem ligados ao telefone, sem depuração e sem espelhamento.
- **Toques fantasmas** continuam mesmo com a tela apagada.

## Ler QR code e reconhecimento facial com as câmeras do telefone quebradas

Veja [docs/espelhar-tela-linux.md](espelhar-tela-linux.md#ler-qr-code-sem-a-câmera-do-telefone-com-câmera-quebrada): dá para ler o QR pela câmera do Mac com um leitor de QR de webcam (ou o app Fotos/Câmera, se o Mac tiver) e colar o conteúdo com `Cmd+V` no campo do telefone, pela janela do scrcpy. A mesma ressalva sobre reconhecimento facial se aplica: não há um substituto seguro para a câmera nesse caso.

Aproveite para fazer backup das fotos enquanto o aparelho ainda responde.
