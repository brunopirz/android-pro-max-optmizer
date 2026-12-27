# Root com Magisk no Moto G 5S (XT1792, Android 8.1)

Registro do processo de root feito em 27 de dezembro de 2026, via Claude Code com ADB e Fastboot, em um PC com Windows 11.

Dados pessoais foram retirados: serial, contas e senhas.

## Pré-requisitos

| Item | Valor |
|---|---|
| Modelo | Moto G 5S (XT1792), codinome `montana` |
| Android | 8.1.0, build OPPS28.65-37-7-11 |
| Chip | Qualcomm MSM8937, armeabi-v7a (32-bit) |
| Bootloader | Desbloqueado previamente com chave oficial da Motorola |
| Bateria | Sem carga (funciona apenas no cabo) |

## Firmware stock

O boot.img deve ser do firmware exato instalado no aparelho. Para o XT1792 RETBR:

- **Arquivo:** `XT1792_MONTANA_RETBR_8.1.0_OPPS28.65-37-7-11_cid50_subsidy-DEFAULT_regulatory-DEFAULT_CFC.xml.zip`
- **Tamanho:** ~1,5 GB
- **MD5:** `a23db629a0d66d7efb5e016f9c457400`
- **Fonte:** Android File Host (terceiro; verificar o hash antes de usar)

Extrair o `boot.img` (16 MB, cabeçalho `ANDROID!`) de dentro do zip.

## Versão do Magisk

**Magisk v31.1 falhou** com `Unable to unpack boot image` no Moto G 5S (armeabi-v7a, 32-bit). O erro ocorreu no `magiskboot` durante o passo de unpack. A causa provável é incompatibilidade do toolchain do v31 com binários ARM 32-bit (histórico: v26.4 corrigiu um problema semelhante).

**Magisk v27.0 funcionou** sem problemas. É a última versão estável com suporte sólido a ARM 32-bit. Mínimo: Android 5.0.

## Passos

### 1. Instalar o app do Magisk

```
adb -s <serial> install Magisk-v27.0.apk
```

### 2. Enviar o boot.img stock para o aparelho

```
adb -s <serial> push boot_stock.img /sdcard/Download/boot.img
```

### 3. Patchear com o Magisk

No aparelho, abrir o Magisk > Instalar > Selecionar e corrigir um arquivo > Download/boot.img.

Manter marcado: "Manter AVB 2.0/dm-verity" e "Manter criptografia forçada".

O app cria `/sdcard/Download/magisk_patched-27000_XXXXX.img`.

### 4. Puxar a imagem patcheada

```
adb -s <serial> pull /sdcard/Download/magisk_patched-27000_XXXXX.img magisk_patched.img
```

### 5. Gravar via fastboot

```
adb -s <serial> reboot bootloader
fastboot -s <serial> flash boot magisk_patched.img
fastboot -s <serial> reboot
```

A mensagem `is-logical:boot: not found` é normal neste modelo.

**Atenção:** com bateria morta, o aparelho deve estar no carregador de parede durante todo o processo. Um desligamento durante o flash pode exigir reflash via fastboot.

### 6. Configuração adicional

Na primeira abertura do Magisk, ele pede uma "configuração adicional" e reinicia. Isso é normal.

### 7. Autorizar o shell

Depois do reinício, o `su` via ADB retorna "Permission denied" mesmo com resposta automática em "Permitir". Isso acontece porque o shell (UID 2000) fica negado por padrão.

**Solução:** Magisk > aba SuperUsuário > ativar o toggle de `[SharedUID] Shell (com.android.shell)`.

Depois disso, `su -c 'id'` retorna `uid=0(root)`.

## Zygisk e DenyList

Para esconder o root de apps de banco:

1. Magisk > Configurações > ativar **Zygisk**
2. Magisk > Configurações > ativar **Aplicar Lista de negação**
3. Reiniciar
4. Magisk > Configurações > **Configurar Lista de negação** > marcar os apps (99, iFood, apps de banco)

O Zygisk intercepta o carregamento dos apps marcados e esconde o Magisk. Não é 100% garantido, pois alguns apps usam verificações adicionais.

## Como desfazer

- **Pelo app:** Magisk > Desinstalar Magisk > Restaurar imagens
- **Pelo fastboot:** `fastboot -s <serial> flash boot boot_stock.img`

## Falhas e lições

| Situação | O que aconteceu | Solução |
|---|---|---|
| Magisk v31.1 em ARM 32-bit | `Unable to unpack boot image` | Usar Magisk v27.0 |
| `su` negado após root | Shell (UID 2000) fica negado por padrão | Ativar na aba SuperUsuário |
| Resposta automática em "Permitir" não resolve | A negação do shell é uma policy, não a resposta padrão | Ativar o toggle do shell na aba SuperUsuário |
| `stay_on_while_plugged_in` perdido | O flash do boot reinicia e perde settings de runtime | Reaplicar com `settings put global stay_on_while_plugged_in 3` |
| Tela bloqueando durante o processo | Sem `stay_on`, a tela apaga e os toques falham | Reaplicar `stay_on` antes de operar pela tela |
| Screenshot de 12 KB | Tela desligada no momento da captura | Ligar a tela com `input keyevent 26` + `82` antes |
