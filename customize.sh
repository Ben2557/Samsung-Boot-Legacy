#!/sbin/sh
# =============================================================
#  Samsung Boot Legacy — customize.sh
#  Compatible : Magisk v20.4+ | KernelSU | Apatch
# =============================================================

SKIPUNZIP=1  # Extraction manuelle ci-dessous

# ─────────────────────────────────────────────────────────────
# CONSTANTES
# ─────────────────────────────────────────────────────────────

# Chemins système Samsung cibles
TARGET_MEDIA="$MODPATH/system/media"
TARGET_AUDIO="$MODPATH/system/media/audio/ui"

# Liste des packs disponibles (label affiché | dossier dans le zip)
# Format : "Label§Dossier"
PACKS="
Samsung Experience 9.0 (Galaxy S9 — 2018)§SamsungExperience-9.0
"
# → Ajouter ici les futurs packs dans le même format :
# TouchWiz 2010 (Galaxy S — i9000)§TouchWiz-2010
# One UI 1.0 (Galaxy S10 — 2019)§OneUI-1.0
# etc.

# ─────────────────────────────────────────────────────────────
# HELPERS
# ─────────────────────────────────────────────────────────────

print_banner() {
  ui_print " "
  ui_print "╔══════════════════════════════════════╗"
  ui_print "║       Samsung Boot Legacy v1.0       ║"
  ui_print "║          by Benj2557                 ║"
  ui_print "╚══════════════════════════════════════╝"
  ui_print " "
}

# Attend un appui Volume+ (retourne 0) ou Volume- (retourne 1)
# Timeout 15s → retourne 1 (Non) par défaut
wait_for_volume() {
  local timeout=15
  local elapsed=0
  while [ $elapsed -lt $timeout ]; do
    local event
    event=$(getevent -lc 1 2>/dev/null)
    echo "$event" | grep -q "KEY_VOLUMEUP.*DOWN"   && return 0
    echo "$event" | grep -q "KEY_VOLUMEDOWN.*DOWN" && return 1
    sleep 0.5
    elapsed=$((elapsed + 1))
  done
  # Timeout → Non
  return 1
}

# Affiche une question et attend la réponse par volume keys
# Usage : ask_yn "Question ?"  → retourne 0 (oui) ou 1 (non)
ask_yn() {
  ui_print "  ┌─ $1"
  ui_print "  │   Vol+  ✔  Oui"
  ui_print "  └─  Vol-  ✘  Non"
  wait_for_volume
  return $?
}

# ─────────────────────────────────────────────────────────────
# DÉTECTION DEVICE
# ─────────────────────────────────────────────────────────────

detect_device() {
  local model
  model=$(getprop ro.product.model 2>/dev/null || echo "Unknown")
  local brand
  brand=$(getprop ro.product.brand 2>/dev/null || echo "Unknown")
  ui_print "- Appareil détecté : $brand $model"

  # Avertissement si non-Samsung
  echo "$brand" | grep -qi "samsung" || {
    ui_print " "
    ui_print "  ⚠  ATTENTION : appareil non-Samsung détecté !"
    ui_print "  ⚠  Ce module est conçu pour Samsung uniquement."
    ui_print " "
    ask_yn "Continuer quand même ?" || abort "! Installation annulée."
  }
}

# ─────────────────────────────────────────────────────────────
# MENU DE SÉLECTION
# ─────────────────────────────────────────────────────────────

select_pack() {
  ui_print " "
  ui_print "━━━━━━ Sélection de l'animation ━━━━━━"
  ui_print "  Appuyez Vol+ pour sélectionner,"
  ui_print "  Vol- pour passer au suivant."
  ui_print " "

  CHOSEN_DIR=""
  CHOSEN_LABEL=""

  # Parcourt chaque pack
  local IFS_BACKUP="$IFS"
  IFS="
"
  for entry in $PACKS; do
    IFS="$IFS_BACKUP"

    # Ignorer les lignes vides
    [ -z "$(echo "$entry" | tr -d ' \n')" ] && continue

    local label
    local dir
    # "§" occupe deux octets en UTF-8 : cut le refuse, on découpe donc avec le shell
    label="${entry%%§*}"
    dir="${entry#*§}"

    ask_yn "$label ?" && {
      CHOSEN_DIR="$dir"
      CHOSEN_LABEL="$label"
      break
    }
  done

  IFS="$IFS_BACKUP"

  if [ -z "$CHOSEN_DIR" ]; then
    ui_print " "
    ui_print "  Aucune animation sélectionnée."
    ui_print "  Utilisation de l'animation par défaut :"
    ui_print "  → Samsung Experience 9.0"
    CHOSEN_DIR="SamsungExperience-9.0"
    CHOSEN_LABEL="Samsung Experience 9.0 (défaut)"
  fi
}

# ─────────────────────────────────────────────────────────────
# OPTION SON
# ─────────────────────────────────────────────────────────────

select_sound() {
  ui_print " "
  ui_print "━━━━━━ Sons de démarrage / extinction ━━━━━━"
  INSTALL_SOUND=false

  # Vérifie qu'un dossier son existe pour ce pack
  local sound_dir="sounds/$CHOSEN_DIR"
  unzip -l "$ZIPFILE" "$sound_dir/*" 2>/dev/null | grep -q "$sound_dir/" && {
    ask_yn "Installer les sons associés ($CHOSEN_LABEL) ?" && INSTALL_SOUND=true
  } || {
    ui_print "  (Pas de sons disponibles pour ce pack)"
  }
}

# ─────────────────────────────────────────────────────────────
# INSTALLATION
# ─────────────────────────────────────────────────────────────

do_install() {
  ui_print " "
  ui_print "━━━━━━ Installation ━━━━━━"
  ui_print "- Pack : $CHOSEN_LABEL"
  ui_print "- Sons : $INSTALL_SOUND"
  ui_print " "

  # Créer les répertoires cibles
  mkdir -p "$TARGET_MEDIA"
  mkdir -p "$TARGET_AUDIO"

  # ── Animations ──
  ui_print "- Extraction des animations..."
  unzip -o "$ZIPFILE" "animations/$CHOSEN_DIR/*" -d "$TMPDIR" >&2

  local anim_src="$TMPDIR/animations/$CHOSEN_DIR"
  local installed_anim=0

  for qmg_file in bootsamsung.qmg bootsamsungloop.qmg shutdown.qmg; do
    if [ -f "$anim_src/$qmg_file" ]; then
      cp "$anim_src/$qmg_file" "$TARGET_MEDIA/$qmg_file"
      ui_print "  ✔ $qmg_file"
      installed_anim=$((installed_anim + 1))
    fi
  done

  [ $installed_anim -eq 0 ] && abort "! Aucun fichier .qmg trouvé pour $CHOSEN_DIR"

  # ── Sons ──
  if $INSTALL_SOUND; then
    ui_print "- Extraction des sons..."
    unzip -o "$ZIPFILE" "sounds/$CHOSEN_DIR/*" -d "$TMPDIR" >&2

    local sound_src="$TMPDIR/sounds/$CHOSEN_DIR"

    for ogg_file in PowerOn.ogg PowerOff.ogg; do
      if [ -f "$sound_src/$ogg_file" ]; then
        cp "$sound_src/$ogg_file" "$TARGET_AUDIO/$ogg_file"
        ui_print "  ✔ $ogg_file"
      fi
    done
  fi

  # ── Permissions ──
  ui_print "- Application des permissions..."
  set_perm_recursive "$MODPATH" root root 0755 0644
  # Les fichiers média doivent être lisibles par le système
  set_perm_recursive "$TARGET_MEDIA" root root 0755 0644 "u:object_r:system_file:s0"
  set_perm_recursive "$TARGET_AUDIO"  root root 0755 0644 "u:object_r:system_file:s0"
}

# ─────────────────────────────────────────────────────────────
# RÉSUMÉ FINAL
# ─────────────────────────────────────────────────────────────

print_summary() {
  ui_print " "
  ui_print "╔══════════════════════════════════════╗"
  ui_print "║           Installation OK !          ║"
  ui_print "╠══════════════════════════════════════╣"
  ui_print "║ Animation : $CHOSEN_LABEL"
  $INSTALL_SOUND && \
  ui_print "║ Sons      : Installés" || \
  ui_print "║ Sons      : Non installés"
  ui_print "╠══════════════════════════════════════╣"
  ui_print "║  Redémarrez pour voir l'animation.   ║"
  ui_print "╚══════════════════════════════════════╝"
  ui_print " "
}

# ─────────────────────────────────────────────────────────────
# POINT D'ENTRÉE
# ─────────────────────────────────────────────────────────────

print_banner
detect_device
select_pack
select_sound
do_install
print_summary
