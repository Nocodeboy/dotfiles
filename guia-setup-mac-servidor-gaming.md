# Guía de montaje: Mac mini, servidor y PC de juegos

**Equipos**
- **Mac mini M6 24 GB / 512 GB:** máquina principal de trabajo e IA local.
- **ASUS TUF FX505DY:** servidor 24/7 con Ubuntu Server, Coolify, Immich, Jellyfin, n8n, Postiz, Uptime Kuma, Tailscale, Samba y Time Machine.
- **PC de sobremesa** (i5-4690K, RX 570, SSD 850 EVO): juegos y emulación con RetroBat.
- **MacBook Air M5:** portátil de trabajo. Se configura con los mismos dotfiles en unos 30 minutos.

Archivos que acompañan a esta guía: `Brewfile` y `ajustes-mac.sh`.

---

## Parte 1: Mac mini

### 1.1 Primer arranque
1. Configura el Mac **sin el Asistente de Migración**. Desde Windows no aporta casi nada; tus archivos los traes después desde Google Drive o el WD Elements.
2. Inicia sesión con tu Apple ID y **activa FileVault**, con la clave de recuperación guardada en iCloud.
3. Actualiza macOS: **Ajustes → General → Actualización de software**.
4. **Monitores:** en Ajustes → Pantallas, elige la resolución que *parece* **2560×1440** para cada monitor 4K de 27". Coloca bien los dos y marca cuál es el principal (el que lleva la barra de menús).
   - Monitor 1: cable HDMI al puerto HDMI del Mac.
   - Monitor 2: cable USB-C a HDMI (UGREEN 4K a 60 Hz) a un puerto USB-C o Thunderbolt.

### 1.2 Homebrew y aplicaciones
Abre **Terminal** y ejecuta:

```bash
# 1. Herramientas de línea de comandos de Apple (necesarias para git y compilar)
xcode-select --install

# 2. Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"

# 3. Carpeta de dotfiles: copia aquí el Brewfile y ajustes-mac.sh
mkdir -p ~/dotfiles && cd ~/dotfiles
brew bundle --file=~/dotfiles/Brewfile

# 4. Ajustes de Finder, Dock y teclado
bash ~/dotfiles/ajustes-mac.sh
```

Si alguna aplicación falla en `brew bundle` (a veces cambian de nombre), búscala con `brew search nombre` y corrige el Brewfile.

### 1.3 Configurar las aplicaciones clave
| App | Qué hacer |
|---|---|
| **Logi Options+** | Conecta el MK950 y elige la **distribución de Mac** para que ⌘ y ⌥ queden en su sitio |
| **Raycast** | Asígnale **⌘ Espacio**. Antes quita ese atajo a Spotlight en Ajustes → Teclado → Atajos → Spotlight. Activa *Clipboard History* |
| **Rectangle** | Deja los atajos por defecto: ⌃⌥← y ⌃⌥→ ponen la ventana en la mitad izquierda o derecha |
| **AltTab** | Atajo ⌥ Tab, o ⌘ Tab si quieres sustituir el de Apple |
| **Stats** | Muestra en la barra la CPU, la RAM y la temperatura |
| **OrbStack** | Ábrelo una vez. Te da `docker` y `docker compose` en la terminal |
| **Tailscale** | Inicia sesión con la misma cuenta que usarás en el servidor |
| **Google Drive** | Elige *Transmitir archivos* para no llenar los 512 GB |

### 1.4 Terminal, Node, Python y herramientas
```bash
# Prompt bonito y útil
echo 'eval "$(starship init zsh)"' >> ~/.zshrc

# mise: gestor de versiones (Node LTS + Python)
echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
source ~/.zshrc
mise use -g node@lts python@3.12

# CLIs de tu stack
npm install -g vercel
gh auth login            # GitHub
supabase login           # Supabase
vercel login             # Vercel

# Claude Code (instalador oficial)
curl -fsSL https://claude.ai/install.sh | bash
```

**Git:**
```bash
git config --global user.name "Germán Huertas"
git config --global user.email "TU_EMAIL_DE_GITHUB"
git config --global init.defaultBranch main
git config --global pull.rebase true
```

### 1.5 Claves SSH (GitHub y servidor)
```bash
ssh-keygen -t ed25519 -C "macmini-german"
# Pulsa Enter para aceptar la ruta y pon una frase de contraseña
gh ssh-key add ~/.ssh/id_ed25519.pub --title "Mac mini"
```

Crea `~/.ssh/config` (sustituye `servidor` por el nombre que tenga en Tailscale):
```
Host *
  AddKeysToAgent yes
  UseKeychain yes
  IdentityFile ~/.ssh/id_ed25519

Host server
  HostName servidor          # nombre de Tailscale (MagicDNS)
  User german
```
Cuando el servidor esté montado (Parte 2), copia tu clave con `ssh-copy-id server` y entra con `ssh server`.

### 1.6 Dotfiles en GitHub (para el MacBook Air)
```bash
cd ~/dotfiles
cp ~/.zshrc ~/.gitconfig .
cp ~/.ssh/config ssh_config        # SOLO el config, NUNCA la clave privada
git init && git add . && git commit -m "Dotfiles iniciales"
gh repo create dotfiles --private --source=. --push
```
Para configurar el **MacBook Air**: instala Homebrew, ejecuta `gh repo clone dotfiles ~/dotfiles`, luego `brew bundle` y `bash ajustes-mac.sh`. Genera ahí **otra clave SSH distinta**.

### 1.7 IA en local (Qwen y compañía)
- **LM Studio:** el más cómodo para probar modelos. Busca *Qwen3-30B-A3B* en versión **Q4_K_M**, que ocupa unos 18 GB.
- **Ollama:** el mejor para usarlo desde n8n o con la API (`http://localhost:11434`).
  ```bash
  brew services start ollama
  ollama pull qwen3:30b-a3b      # el nombre exacto puede variar: ollama.com/library/qwen3
  ollama run qwen3:30b-a3b
  ```
- **Dar más memoria a la GPU.** macOS solo deja usar a la GPU unos 16 GB de los 24. Para subirlo a 20 GB:
  ```bash
  sudo sysctl iogpu.wired_limit_mb=20480     # dura hasta que reinicies
  ```
  Para que se aplique siempre al arrancar, crea este archivo de arranque del sistema (un LaunchDaemon):
  ```bash
  sudo tee /Library/LaunchDaemons/com.german.iogpu.plist >/dev/null <<'EOF'
  <?xml version="1.0" encoding="UTF-8"?>
  <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
  <plist version="1.0"><dict>
    <key>Label</key><string>com.german.iogpu</string>
    <key>ProgramArguments</key>
    <array><string>/usr/sbin/sysctl</string><string>iogpu.wired_limit_mb=20480</string></array>
    <key>RunAtLoad</key><true/>
  </dict></plist>
  EOF
  sudo launchctl load /Library/LaunchDaemons/com.german.iogpu.plist
  ```
  Para deshacerlo: `sudo launchctl unload ...` sobre el mismo archivo, luego bórralo y reinicia.
  ⚠️ Con un modelo de 18 GB cargado le quedan unos 6 GB al sistema: cierra Chrome y Docker mientras lo uses.

### 1.8 Copias de seguridad del Mac
- **Mientras no tengas el servidor:** conecta el WD Elements y elígelo en **Ajustes → General → Time Machine → Añadir disco de copia**. Ojo: lo formatea.
- **Con el servidor montado:** Time Machine por red a la carpeta compartida `TimeMachine` del servidor (ver 2.6).
- Los documentos importantes, en Google Drive.

---

## Parte 2: Servidor (ASUS TUF FX505DY)

### 2.1 Instalar Ubuntu Server
1. Descarga **Ubuntu Server 24.04 LTS** y grábalo en un USB con balenaEtcher (desde el Mac: `brew install --cask balenaetcher`).
2. Arranca el portátil desde el USB (F2 o Esc al encender). Elige instalar en el disco interno y **marca "Install OpenSSH server"**. No marques ningún "snap" extra.
3. Usuario: `german`. Nombre del equipo: `servidor`.

### 2.2 Ajustes básicos
```bash
sudo apt update && sudo apt full-upgrade -y
sudo apt install -y unattended-upgrades htop curl git ufw
sudo dpkg-reconfigure -plow unattended-upgrades     # actualizaciones de seguridad automáticas

# Que NO se suspenda al cerrar la tapa
sudo sed -i 's/^#\?HandleLidSwitch=.*/HandleLidSwitch=ignore/' /etc/systemd/logind.conf
sudo sed -i 's/^#\?HandleLidSwitchExternalPower=.*/HandleLidSwitchExternalPower=ignore/' /etc/systemd/logind.conf
sudo systemctl restart systemd-logind

# Que la batería no se quede siempre al 100 % (si tu modelo lo admite)
ls /sys/class/power_supply/          # mira si se llama BAT0 o BAT1
echo 80 | sudo tee /sys/class/power_supply/BAT1/charge_control_end_threshold
```
Si el límite de batería funciona, añádelo a `crontab -e` de root con `@reboot` para que se aplique en cada arranque.

### 2.3 Tailscale (acceso desde cualquier sitio, sin abrir puertos)
```bash
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up --ssh
```
Desde el Mac o el móvil (con Tailscale activo) el servidor responde como `servidor`.

### 2.4 Disco WD Elements (datos y copias)
```bash
lsblk -f                                  # localiza el disco y su UUID
sudo mkdir -p /srv/data
# Si hay que formatearlo (¡borra todo!): sudo mkfs.ext4 -L datos /dev/sdX1
echo 'UUID=TU-UUID  /srv/data  ext4  defaults,nofail  0  2' | sudo tee -a /etc/fstab
sudo mount -a && df -h /srv/data
sudo chown -R german:german /srv/data
mkdir -p /srv/data/{fotos,media,timemachine,backups}
```

### 2.5 Coolify y servicios
```bash
curl -fsSL https://cdn.coollabs.io/coolify/install.sh | sudo bash
```
Abre `http://servidor:8000` desde el Mac (por Tailscale) y crea la cuenta de administrador. Luego, en **Resources → New → Services**, añade:

| Servicio | Para qué | Notas |
|---|---|---|
| **Uptime Kuma** | Vigila que todo esté arriba | Instálalo el primero; avisa por Telegram o email |
| **Immich** | Fotos del móvil, tipo Google Fotos | Pon la carpeta de fotos en `/srv/data/fotos` |
| **Jellyfin** | Pelis y series en la TV, el móvil o la PS5 | Biblioteca en `/srv/data/media` |
| **n8n** | Automatizaciones personales | Puede llamar a Ollama del Mac: `http://macmini:11434` |
| **Postiz** | Programar publicaciones en redes | |

Más adelante, para la tablet de la cocina: **Mealie** (recetas) y **Baby Buddy** (seguimiento del peque).

Seguridad: no abras puertos en el router. Todo va por Tailscale. Si algún día quieres algo público, usa Cloudflare Tunnel.

### 2.6 Samba + Time Machine para el Mac
```bash
sudo apt install -y samba
sudo smbpasswd -a german
sudo tee -a /etc/samba/smb.conf >/dev/null <<'EOF'

[TimeMachine]
   path = /srv/data/timemachine
   valid users = german
   read only = no
   vfs objects = catia fruit streams_xattr
   fruit:metadata = stream
   fruit:time machine = yes
   fruit:time machine max size = 600G

[Datos]
   path = /srv/data
   valid users = german
   read only = no
EOF
sudo systemctl restart smbd
```
En el Mac: Finder → **⌘K** → `smb://servidor/TimeMachine`. Después, Ajustes → Time Machine → **Añadir disco de copia** y elige *TimeMachine*.

### 2.7 Copia externa con restic a Google Drive (regla 3-2-1)
```bash
sudo apt install -y restic rclone
rclone config                       # crea un remoto llamado "gdrive" (Google Drive)
export RESTIC_PASSWORD='UNA_CONTRASEÑA_LARGA'   # ¡guárdala en tu gestor de contraseñas!
restic -r rclone:gdrive:backups/servidor init
restic -r rclone:gdrive:backups/servidor backup /srv/data/fotos /data/coolify
```
Automatízalo cada noche con un script en `/usr/local/bin/backup.sh` y una línea en `crontab -e`:
```
30 3 * * * /usr/local/bin/backup.sh >> /var/log/backup.log 2>&1
```
Dentro del script, después del backup, añade `restic forget --keep-daily 7 --keep-weekly 4 --keep-monthly 6 --prune`.
No copies `/srv/data/media` ni `timemachine` a Drive: ocupan mucho y no caben en 2 TB.

---

## Parte 3: PC de juegos y emulación

### 3.1 Sistema
- El i5-4690K **no cumple oficialmente los requisitos de Windows 11**. Opciones:
  1. **Windows 10** tal cual: sin parches de seguridad desde octubre de 2025, pero aceptable para un PC que solo usa juegos y emuladores.
  2. Windows 11 saltándose los requisitos con Rufus: funciona, pero no está soportado.
  3. **Batocera** (Linux), si solo quieres emulación: arranca directo a los juegos.
- La recomendación es la opción 1 con **RetroBat**, que era nuestro plan: es lo más sencillo con el mando de PS5.
- Mete el SSD 850 EVO como disco del sistema y usa el HDD para las ROMs.

### 3.2 RetroBat
1. Descárgalo de retrobat.org e instálalo en `C:\RetroBat`.
2. Coloca las ROMs y BIOS **que poseas legalmente** en `roms\<sistema>` y `bios`.
3. Configura el mando y activa *Iniciar con Windows* para que funcione como una consola.

### 3.3 Qué esperar de la RX 570 con el i5-4690K
| Sistema | Rendimiento |
|---|---|
| NES, SNES, Mega Drive, arcade, PS1, N64 | ✅ Perfecto |
| PS2, GameCube, Wii, PSP, DS | ✅ Muy bien, con mejora de resolución 2–3× |
| Dreamcast, Saturn | ✅ Bien |
| Wii U, 3DS | 🟡 Bien en la mayoría de juegos |
| PS3, Switch | 🔴 Solo juegos ligeros; la CPU se queda corta |

**Extra:** con **Moonlight + Sunshine** puedes jugar en la TV a lo que tengas en este PC.

---

## Checklist rápido para el miércoles
- [ ] Mac: FileVault, macOS actualizado y los dos monitores a 2560×1440
- [ ] `xcode-select --install`, Homebrew, `brew bundle` y `ajustes-mac.sh`
- [ ] Logi Options+, Raycast, Rectangle, Tailscale y Google Drive
- [ ] Starship, mise, git, SSH, `gh`, `supabase`, `vercel` y Claude Code
- [ ] Repositorio privado de dotfiles en GitHub
- [ ] Time Machine al WD Elements (provisional)
- [ ] LM Studio u Ollama, el LaunchDaemon de la GPU y probar Qwen3-30B-A3B
- [ ] Servidor: Ubuntu, Tailscale, Coolify, Uptime Kuma e Immich (fin de semana)
