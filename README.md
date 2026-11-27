# GPS Tracker (Celular -> Computador)

Sistema completo de rastreamento GPS com **Aplicativo Nativo Android (Flutter)** rodando em segundo plano (mesmo com a tela bloqueada) e **Painel Web em Tempo Real no PC** (FastAPI + WebSocket + SQLite + Mapa Leaflet).

---

## Estrutura do Projeto

- `server/` — Servidor Python (FastAPI + SQLite + WebSocket) e painel de mapa ao vivo para o PC.
- `mobile_app/` — Aplicativo nativo Android em Flutter com Foreground Service (`flutter_background_service` + `geolocator`), envio de nível de bateria e fila offline automática.
- `iniciar_servidor.bat` — Inicia o servidor e abre o mapa no PC (para uso na mesma rede Wi-Fi).
- `iniciar_com_tunel_4g.bat` — Inicia o servidor + túnel HTTPS gratuito (Cloudflare) para rastrear o celular na rua via **4G/5G** sem precisar abrir portas no roteador.
- `compilar_apk_local.ps1` — Script automatizado para compilar o `GPSTracker.apk` caso instale o Flutter localmente.
- `.github/workflows/build-apk.yml` — Compila o `.apk` gratuitamente na nuvem do GitHub sem precisar instalar Android Studio no PC.

---

## 1. Como abrir o Painel no Computador

Dê dois cliques em **`iniciar_servidor.bat`** (ou **`iniciar_com_tunel_4g.bat`** se quiser rastrear o celular fora do Wi-Fi de casa).

O navegador abrirá automaticamente em:
- `http://localhost:8765`

No canto superior esquerdo do painel, clique em **Conectar Celular** para copiar o endereço IP da sua máquina (ou o link HTTPS do túnel) e, opcionalmente, ativar o token de segurança.

---

## 2. Como gerar e instalar o APK no Celular

Como este PC ainda não possui o Flutter / Android Studio (~3 GB) instalado, há duas formas prontas de gerar o `.apk`:

### Opção A — Compilar na nuvem sem instalar nada no PC (Mais rápida)
1. Crie um repositório privado no GitHub e suba o conteúdo desta pasta `GPSTracker`.
2. Na aba **Actions** do GitHub, o fluxo **Build Android APK** vai rodar automaticamente e gerar o arquivo **`GPSTracker-Android-APK`** pronto para baixar e instalar no celular.

### Opção B — Compilar localmente no seu PC
1. Instale o Flutter SDK e o Android SDK.
2. Execute no PowerShell:
   ```powershell
   .\compilar_apk_local.ps1
   ```
3. O instalador `GPSTracker.apk` será salvo na raiz desta pasta.

---

## 3. Configuração no Celular Android

1. Instale e abra o app **GPS Tracker**.
2. Cole a **URL do Servidor no PC** exibida no botão *Conectar Celular* do painel (ex.: `http://192.168.x.x:8765` no Wi-Fi ou `https://xxxx.trycloudflare.com` no 4G/5G).
3. Toque em **Testar Conexão** para confirmar a comunicação com o computador.
4. Toque em **Iniciar Rastreamento em 2º Plano** e conceda a permissão **"Permitir o tempo todo"** para que o Android continue enviando a posição mesmo com a tela apagada.
