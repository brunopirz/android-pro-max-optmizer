# Internet do PC no celular via USB (reverse tethering)

Compartilhar a internet do computador com o celular pelo cabo USB, sem Wi-Fi e sem dados móveis.

## Gnirehtet (recomendado)

Ferramenta da Genymobile (mesmos criadores do scrcpy). Cria um túnel VPN reverso via ADB. Não precisa de root, mas funciona melhor com root. Não instala nada permanente no celular.

- **Repositório:** https://github.com/Genymobile/gnirehtet
- **Funciona em:** Windows, Linux e macOS
- **Requisito:** ADB funcionando e depuração USB ativa

### Instalação e uso

1. Baixar o release mais recente do repositório (`.zip` para Windows, `.tar.gz` para Linux)
2. Extrair e rodar:

```bash
# Linux
./gnirehtet run -s <serial>

# Windows
gnirehtet.exe run -s <serial>
```

3. Na primeira vez, o celular pede para aceitar a conexão VPN — tocar em OK
4. A internet do PC passa para o celular enquanto o comando estiver rodando
5. Para parar: Ctrl+C no terminal

### Notas

- Se houver mais de um aparelho no USB, usar `-s <serial>` para escolher
- O DNS do PC é usado por padrão
- Em aparelhos com root, o Gnirehtet pode configurar as rotas diretamente, sem o popup de VPN
- Funciona com qualquer versão de Android a partir do 5.0

## Alternativa manual (com root)

Para quem não quer instalar o Gnirehtet ou precisa de mais controle. Requer root e ADB.

```bash
# No PC: habilitar forwarding e compartilhar a conexão
adb -s <serial> shell su -c 'ip route add default via <ip-do-pc>'
adb -s <serial> shell su -c 'ndc resolver setnetdns 97 "" 8.8.8.8 8.8.4.4'
```

Os endereços e rotas variam conforme a rede. O método com Gnirehtet é mais prático.

## Alternativa: Wi-Fi hotspot do PC

Se o PC tiver Wi-Fi, criar um hotspot e conectar o celular. Não usa cabo, mas funciona sem root e sem ferramentas extras.

- **Linux:** `nmcli device wifi hotspot ssid MeuPC password senha123`
- **Windows:** Configurações > Rede > Hotspot móvel
