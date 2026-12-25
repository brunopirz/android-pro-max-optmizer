# Espelhar a tela do telefone no Windows (tela trincada)

Usa o [scrcpy](https://github.com/Genymobile/scrcpy): a tela do telefone aparece numa janela do PC, controlada por mouse e teclado. Não é emulador e não precisa de root.

## Instalar

Com `winget` (traz o `adb` junto):

```powershell
winget install --exact Genymobile.scrcpy
```

Alternativas, se preferir:

```powershell
# Chocolatey
choco install scrcpy
choco install adb    # se ainda não tiver

# Scoop
scoop install scrcpy
scoop install adb    # se ainda não tiver
```

Sem gerenciador de pacotes: baixe o zip da última versão em [Releases](https://github.com/Genymobile/scrcpy/releases) (`scrcpy-win64-v5.2.zip` para a maioria dos PCs; `scrcpy-winarm64-v5.2.zip` para Windows ARM) e extraia.

## Usar

Ative a depuração USB no telefone, conecte o cabo e rode:

```powershell
scrcpy --stay-awake --turn-screen-off
```

Se instalou pelo zip, abra o terminal dentro da pasta extraída (arquivo `open_a_terminal_here.bat`) antes de rodar o comando.

- `--turn-screen-off` apaga a tela do telefone e mantém a imagem no PC.
- `--stay-awake` impede que ele durma enquanto está no cabo.
- Botão direito do mouse: voltar.
- Sem cabo (mesma rede Wi-Fi), com o cabo conectado na primeira vez: `scrcpy --tcpip`

## Se não conectar

```powershell
adb devices
```

- **`unauthorized`:** aceite "Permitir depuração USB" no telefone. Cada PC pede a própria autorização.
- **Lista vazia:** troque o cabo ou a porta USB (alguns cabos só carregam); instale o driver USB do fabricante do telefone se o Windows não o reconhecer.

## Tela muito danificada

- **Ainda visível em parte:** ligue um mouse ao telefone por um adaptador OTG para ativar a depuração e tocar em "Permitir".
- **Toque morto, mas a imagem aparece:** o modo `scrcpy --otg` usa o mouse e o teclado do PC como se fossem ligados ao telefone, sem depuração e sem espelhamento.
- **Toques fantasmas** continuam mesmo com a tela apagada.

## Ler QR code e reconhecimento facial com as câmeras do telefone quebradas

Veja [docs/espelhar-tela-linux.md](espelhar-tela-linux.md#ler-qr-code-sem-a-câmera-do-telefone-com-câmera-quebrada): o método de ler o QR pela webcam e colar o conteúdo pela janela do scrcpy funciona igual no Windows, trocando `zbarcam`/`xclip` por um leitor de QR via webcam do Windows (ex.: o app Câmera, ou qualquer leitor de QR de webcam) e `Ctrl+V` no campo do telefone. A mesma ressalva sobre reconhecimento facial se aplica: não há um substituto seguro para a câmera nesse caso.

Aproveite para fazer backup das fotos enquanto o aparelho ainda responde.
