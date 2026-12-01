#!/bin/bash
# Instalador del Mac de Germán: herramientas de Apple + Homebrew + apps + ajustes
# Uso:  bash ~/dotfiles/instalar.sh
# Se puede ejecutar varias veces sin problema: lo que ya esté instalado se salta.

DOT="$HOME/dotfiles"

# Brewfile: el que se pase como argumento; si no, Brewfile.air en un MacBook Air y Brewfile en el resto
if [ -n "$1" ]; then
  BREWFILE="$1"
elif system_profiler SPHardwareDataType 2>/dev/null | grep -q "MacBook Air"; then
  BREWFILE="$DOT/Brewfile.air"
else
  BREWFILE="$DOT/Brewfile"
fi

echo ""
echo "════════════════════════════════════════════"
echo "  Instalador del Mac mini de Germán"
echo "════════════════════════════════════════════"

# 1) Herramientas de línea de comandos de Apple
if ! xcode-select -p >/dev/null 2>&1; then
  echo ""
  echo "→ Paso 1/5: instalando las herramientas de Apple..."
  xcode-select --install
  echo ""
  echo "👉 Se ha abierto una ventana: pulsa INSTALAR y acepta."
  echo "   Cuando termine (5-10 min), vuelve a escribir:"
  echo ""
  echo "      bash ~/dotfiles/instalar.sh"
  echo ""
  exit 0
fi
echo "✔ Paso 1/5: herramientas de Apple ya instaladas"

# 2) Homebrew
if [ ! -x /opt/homebrew/bin/brew ]; then
  echo ""
  echo "→ Paso 2/5: instalando Homebrew."
  echo "  Te pedirá la CONTRASEÑA DEL MAC (no verás lo que escribes: es normal)"
  echo "  y que pulses ENTER para continuar."
  echo ""
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" || {
    echo "✘ Homebrew no se ha instalado. Haz una foto de este error y mándasela a Claude."; exit 1; }
fi
if ! grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null; then
  echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
echo "✔ Paso 2/5: Homebrew listo ($(brew --version | head -1))"

# 3) Apps y herramientas del Brewfile
echo ""
echo "→ Paso 3/5: instalando apps de $(basename "$BREWFILE") (tarda un rato, ve a por un café ☕)."
echo "  Alguna app puede pedir otra vez la contraseña del Mac."
echo ""
# Homebrew 7 exige marcar como de confianza los taps de terceros (Supabase es oficial)
brew tap supabase/tap >/dev/null 2>&1 && brew trust supabase/tap >/dev/null 2>&1 || true
if brew bundle --file="$BREWFILE"; then
  echo "✔ Paso 3/5: todas las apps instaladas"
else
  echo ""
  echo "⚠ Paso 3/5: alguna app ha fallado (arriba pone cuál). El resto sí se ha instalado."
  echo "  Haz una foto de los errores y mándasela a Claude."
fi

# 4) Ajustes de macOS (Finder, Dock, teclado, capturas)
echo ""
echo "→ Paso 4/5: ajustes de macOS"
bash "$DOT/ajustes-mac.sh"

# 5) Terminal: prompt Starship + mise (Node/Python)
echo ""
echo "→ Paso 5/5: configurando la terminal"
touch "$HOME/.zshrc"
grep -q 'starship init zsh' "$HOME/.zshrc" || echo 'eval "$(starship init zsh)"' >> "$HOME/.zshrc"
grep -q 'mise activate zsh' "$HOME/.zshrc" || echo 'eval "$(mise activate zsh)"' >> "$HOME/.zshrc"
if command -v mise >/dev/null 2>&1; then
  mise use -g node@lts python@3.12 || echo "⚠ mise no ha podido instalar Node/Python; lo vemos luego."
fi
echo "✔ Paso 5/5: terminal configurada"

echo ""
echo "════════════════════════════════════════════"
echo "  🎉 ¡Terminado!"
echo "  Cierra esta ventana de Terminal y abre una nueva."
echo "  Después dile a Claude: \"ya está\""
echo "════════════════════════════════════════════"
