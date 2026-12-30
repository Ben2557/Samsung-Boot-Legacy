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

# Animations, de la plus récente à la plus ancienne
# Format : "Label§Dossier dans animations/§Son d'origine (dossier dans sounds/)"
ANIMATIONS="
Galaxy S10 / S20 / S21 (2019-2021)§OneUI-S10-S21§OneUI-S21
Galaxy S8 / S9 (2017-2018)§SamsungExperience-9.0§GalaxyS9-2018
Galaxy S7 (2016)§GalaxyS7-2016§GalaxyS7-2016
Galaxy S5 / S6 (2014-2015)§GalaxyS5-S6§GalaxyS6-2015
Galaxy S3 / S4 (2012-2013)§GalaxyS3-S4§GalaxyS4-2013
Galaxy S2 (2011)§GalaxyS2-2011§GalaxyS2-2011
Galaxy S (2010)§GalaxyS-2010§GalaxyS-2010
Aucune animation§-§-
"

# Sons, utilisables avec n'importe quelle animation
# Format : "Label§Dossier dans sounds/"
SOUNDS="
Galaxy S21 (2021)§OneUI-S21
Galaxy S20 (2020)§OneUI-S20
Galaxy S10 (2019)§OneUI-S10
Galaxy S9 (2018)§GalaxyS9-2018
Galaxy S8 (2017)§GalaxyS8-2017
Galaxy S7 (2016)§GalaxyS7-2016
Galaxy S6 (2015)§GalaxyS6-2015
Galaxy A5 (2015)§GalaxyA5-2015
Galaxy S5 (2014)§GalaxyS5-2014
Galaxy S4 (2013)§GalaxyS4-2013
Galaxy S3 (2012)§GalaxyS3-2012
Galaxy S2 (2011)§GalaxyS2-2011
Galaxy S (2010)§GalaxyS-2010
Bonus : ExtremeROM§ExtremeROM
"
NO_SOUND="Aucun son§-"

# ─────────────────────────────────────────────────────────────
# HELPERS
# ─────────────────────────────────────────────────────────────

print_banner() {
  ui_print " "
  ui_print "╔══════════════════════════════════════╗"
  ui_print "║       Samsung Boot Legacy v1.1       ║"
  ui_print "║          by Benj2557                 ║"
  ui_print "╚══════════════════════════════════════╝"
  ui_print " "
}

cancel() {
  ui_print " "
  abort "! $1 : installation annulée, rien n'a été modifié."
}

# Attend un appui : Volume+ (0), Volume- (1), ou rien pendant 20 s (2)
# Les autres événements (relâchement, écran tactile, capteurs) sont ignorés
wait_for_volume() {
  local end event
  end=$(($(date +%s) + 20))
  while [ "$(date +%s)" -lt "$end" ]; do
    event=$(timeout 5 getevent -lc 1 2>/dev/null)
    case "$event" in
      *KEY_VOLUMEUP*DOWN*)   return 0 ;;
      *KEY_VOLUMEDOWN*DOWN*) return 1 ;;
    esac
  done
  return 2
}

# Question fermée : Vol+ continue (0), Vol- refuse (1). Sans réponse, tout est annulé.
ask_yn() {
  ui_print "  ┌─ $1"
  ui_print "  │   Vol+  ✔  Oui"
  ui_print "  └─  Vol-  ✘  Non"
  wait_for_volume
  case $? in
    0) return 0 ;;
    1) return 1 ;;
    *) cancel "Pas de réponse" ;;
  esac
}

# Fait défiler une liste de lignes "Label§Valeur" : Vol- passe au suivant, Vol+ choisit.
# Après le dernier choix, la liste recommence. Résultat dans PICK_LABEL et PICK.
choose() {
  local list total i line
  # "§" occupe deux octets en UTF-8 : cut le refuse, on découpe donc avec le shell
  list=$(echo "$1" | grep '§')
  total=$(echo "$list" | wc -l)
  total=$((total))
  i=1
  while true; do
    line=$(echo "$list" | sed -n "${i}p")
    PICK_LABEL="${line%%§*}"
    PICK="${line#*§}"
    ui_print "  ▸ $i/$total  $PICK_LABEL"
    wait_for_volume
    case $? in
      0) ui_print "    ✔ Choisi"; return 0 ;;
      1) i=$((i % total + 1)) ;;
      *) cancel "Pas de réponse" ;;
    esac
  done
}

# ─────────────────────────────────────────────────────────────
# DÉTECTION DEVICE
# ─────────────────────────────────────────────────────────────

detect_device() {
  local model brand
  model=$(getprop ro.product.model 2>/dev/null || echo "Unknown")
  brand=$(getprop ro.product.brand 2>/dev/null || echo "Unknown")
  ui_print "- Appareil détecté : $brand $model"

  # Avertissement si non-Samsung
  echo "$brand" | grep -qi "samsung" || {
    ui_print " "
    ui_print "  ⚠  ATTENTION : appareil non-Samsung détecté !"
    ui_print "  ⚠  Ce module est conçu pour Samsung uniquement."
    ui_print " "
    ask_yn "Continuer quand même ?" || cancel "Appareil non pris en charge"
  }
}

# ─────────────────────────────────────────────────────────────
# MENU DE SÉLECTION
# ─────────────────────────────────────────────────────────────

select_animation() {
  ui_print " "
  ui_print "━━━━━━ 1. Animation ━━━━━━"
  ui_print "  Vol- : suivante    Vol+ : choisir"
  ui_print " "
  choose "$ANIMATIONS"
  ANIM_LABEL="$PICK_LABEL"
  ANIM_DIR="${PICK%%§*}"
  DEFAULT_SOUND="${PICK#*§}"
}

# Le son d'origine de l'animation est proposé en premier, puis "Aucun son", puis tous les autres
select_sound() {
  local line list
  ui_print " "
  ui_print "━━━━━━ 2. Sons de démarrage et d'extinction ━━━━━━"
  ui_print "  Vol- : suivant    Vol+ : choisir"
  ui_print " "
  if [ "$ANIM_DIR" = "-" ]; then
    list="$SOUNDS
$NO_SOUND"
  else
    line=$(echo "$SOUNDS" | grep "§$DEFAULT_SOUND\$")
    list="${line%%§*}, son d'origine§$DEFAULT_SOUND
$NO_SOUND
$(echo "$SOUNDS" | grep -v "§$DEFAULT_SOUND\$")"
  fi
  choose "$list"
  SOUND_LABEL="$PICK_LABEL"
  SOUND_DIR="$PICK"
}

select_all() {
  while true; do
    select_animation
    select_sound
    [ "$ANIM_DIR" = "-" ] && [ "$SOUND_DIR" = "-" ] && cancel "Ni animation ni son choisi"

    ui_print " "
    ui_print "━━━━━━ 3. Récapitulatif ━━━━━━"
    ui_print "  Animation : $ANIM_LABEL"
    ui_print "  Sons      : $SOUND_LABEL"
    ui_print " "
    ask_yn "Installer ce choix ? (Non : recommencer)" && return 0
  done
}

# ─────────────────────────────────────────────────────────────
# INSTALLATION
# ─────────────────────────────────────────────────────────────

# Copie les fichiers demandés d'un dossier du zip. Usage : install_files source cible fichiers...
install_files() {
  local src="$1" target="$2" count=0 file
  shift 2
  unzip -o "$ZIPFILE" "$src/*" -d "$TMPDIR" >&2
  mkdir -p "$target"
  for file in "$@"; do
    [ -f "$TMPDIR/$src/$file" ] || continue
    cp "$TMPDIR/$src/$file" "$target/$file" || abort "! Copie impossible : $file"
    ui_print "  ✔ $file"
    count=$((count + 1))
  done
  [ $count -eq 0 ] && abort "! Aucun fichier trouvé dans $src"
  return 0
}

do_install() {
  ui_print " "
  ui_print "━━━━━━ Installation ━━━━━━"

  if [ "$ANIM_DIR" != "-" ]; then
    ui_print "- Animations"
    install_files "animations/$ANIM_DIR" "$TARGET_MEDIA" bootsamsung.qmg bootsamsungloop.qmg shutdown.qmg
  fi
  if [ "$SOUND_DIR" != "-" ]; then
    ui_print "- Sons"
    install_files "sounds/$SOUND_DIR" "$TARGET_AUDIO" PowerOn.ogg PowerOff.ogg
    [ -f "$TARGET_AUDIO/PowerOff.ogg" ] || ui_print "  (ce pack n'a pas de son d'extinction)"
  fi

  # Le module ne garde que les fichiers choisis, et toujours son module.prop
  rm -rf "$MODPATH/animations" "$MODPATH/sounds"
  [ -f "$MODPATH/module.prop" ] || unzip -o "$ZIPFILE" module.prop -d "$MODPATH" >&2

  # Les fichiers média doivent être lisibles par le système
  ui_print "- Permissions"
  set_perm_recursive "$MODPATH" root root 0755 0644
  set_perm_recursive "$TARGET_MEDIA" root root 0755 0644 "u:object_r:system_file:s0"
}

print_summary() {
  ui_print " "
  ui_print "╔══════════════════════════════════════╗"
  ui_print "║           Installation OK !          ║"
  ui_print "╚══════════════════════════════════════╝"
  ui_print "  Animation : $ANIM_LABEL"
  ui_print "  Sons      : $SOUND_LABEL"
  ui_print "  Redémarrez pour appliquer votre choix."
  ui_print " "
}

# ─────────────────────────────────────────────────────────────
# POINT D'ENTRÉE
# ─────────────────────────────────────────────────────────────

print_banner
detect_device
select_all
do_install
print_summary
