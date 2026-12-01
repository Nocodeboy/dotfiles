# Brewfile — Mac mini M6 de Germán (válido también para el MacBook Air)
# Uso:  brew bundle --file=~/dotfiles/Brewfile
# Si algún nombre falla (Homebrew a veces los cambia): brew search <nombre>

tap "supabase/tap"

# ── Terminal y desarrollo ─────────────────────────────
brew "git"
brew "gh"            # GitHub CLI
brew "mise"          # versiones de Node / Python / etc.
brew "node"          # Node para las apps (plugins de Claude); en la terminal manda mise
brew "uv"            # Python rápido (entornos y paquetes)
brew "starship"      # prompt de la terminal
brew "jq"
brew "wget"
brew "htop"
brew "tree"
brew "rclone"        # Google Drive desde terminal
brew "supabase/tap/supabase"
brew "ollama"        # modelos de IA en local (servicio + CLI)

# ── Apps de productividad ─────────────────────────────
cask "raycast"       # sustituto de Spotlight
cask "alt-tab"       # Alt+Tab estilo Windows
cask "stats"         # CPU/RAM/temperatura en la barra
cask "hiddenbar"     # ocultar iconos de la barra
cask "the-unarchiver"
cask "appcleaner"    # desinstalar apps del todo
cask "logi-options+" # teclado/ratón Logitech

# ── Desarrollo ───────────────────────────────────────
cask "ghostty"       # terminal
cask "orbstack"      # Docker ligero (sustituye a Docker Desktop)

# ── Navegación, nube y red ───────────────────────────
cask "google-chrome"
cask "google-drive"
cask "tailscale-app" # si falla, prueba: cask "tailscale"

# ── IA local ─────────────────────────────────────────
cask "lm-studio"     # interfaz visual para modelos locales

# ── Opcionales (quita el # si los quieres) ───────────
# cask "1password"
# cask "bitwarden"
# cask "obsidian"
# cask "spotify"
# cask "whatsapp"
# cask "vlc"
