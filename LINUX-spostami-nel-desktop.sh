#!/bin/bash
# Collegamento a Obsidian Portable per l'utente corrente. Funziona anche
# eseguendo una copia di questo file sul Desktop, con la chiavetta inserita.
set -u

errore() {
    printf 'Obsidian Portable: %s\n' "$1" >&2
    if command -v zenity >/dev/null; then
        zenity --error --title='Obsidian Portable' --text="$1"
    elif command -v kdialog >/dev/null; then
        kdialog --error "$1"
    elif command -v notify-send >/dev/null; then
        notify-send 'Obsidian Portable' "$1"
    fi
    exit 1
}

cartella_valida() {
    local dir=$1
    [[ -n "$dir" && -f "$dir/LINUX-avvia.sh" && -r "$dir/LINUX-avvia.sh" &&
       -f "$dir/app-linux/obsidian" && -r "$dir/app-linux/resources/icon.png" ]]
}

# Se lo script è stato copiato, cerca l'originale nei normali percorsi USB.
# Accetta automaticamente solo una copia identica in una cartella completa.
# Con più risultati, o con un montaggio non standard, decide l'utente.
script=$(readlink -f -- "$0") || errore 'Impossibile individuare lo script.'
dir=${script%/*}
if ! cartella_valida "$dir"; then
    dir=''
    while IFS= read -r -d '' candidato; do
        base=${candidato%/*}
        cartella_valida "$base" || continue
        cmp -s -- "$script" "$candidato" || continue
        if [[ -n "$dir" ]]; then
            dir=''
            break
        fi
        dir=$base
    done < <(find /media /run/media /mnt -maxdepth 6 \
        \( -name app-linux -o -name app-windows -o -name vault \) -prune -o \
        -type f -name 'LINUX-spostami-nel-desktop.sh' -print0 2>/dev/null)
fi

if [[ -z "$dir" ]]; then
    titolo='Seleziona la cartella ObsidianPortable sulla chiavetta'
    if command -v zenity >/dev/null; then
        dir=$(zenity --file-selection --directory --title="$titolo") || exit 1
    elif command -v kdialog >/dev/null; then
        dir=$(kdialog --title "$titolo" --getexistingdirectory "$HOME") || exit 1
    elif [[ -t 0 ]]; then
        read -r -p "$titolo (percorso): " dir || exit 1
    else
        errore 'Collega la chiavetta e riprova. Se non viene trovata, esegui lo script dalla cartella ObsidianPortable.'
    fi
fi
cartella_valida "$dir" || errore 'Cartella non valida. Scegli quella che contiene LINUX-avvia.sh e app-linux.'
dir=$(readlink -f -- "$dir") || errore 'Cartella non accessibile.'

# Conserva una copia locale della sola icona, visibile anche a USB scollegata.
dati=${XDG_DATA_HOME:-"$HOME/.local/share"}
menu="$dati/applications/obsidian-portable.desktop"
icona="$dati/obsidian-portable/icon.png"
install -Dm644 -- "$dir/app-linux/resources/icon.png" "$icona" || errore 'Impossibile copiare l’icona.'

# Il campo Exec del formato .desktop ha regole di escape diverse da Bash.
# Passa il percorso come unico argomento, anche se contiene spazi o simboli.
avvio="$dir/LINUX-avvia.sh"
avvio=${avvio//\\/\\\\}
avvio=${avvio//\"/\\\"}
avvio=${avvio//\$/\\\$}
avvio=${avvio//\`/\\\`}
avvio=${avvio//%/%%}

provvisorio=$(mktemp) || errore 'Impossibile preparare il collegamento.'
trap 'rm -f -- "$provvisorio"' EXIT
cat > "$provvisorio" <<EOF || errore 'Impossibile scrivere il collegamento.'
[Desktop Entry]
Type=Application
Name=Obsidian (vault istituto)
Comment=Apre il vault Obsidian portabile
Exec=/bin/bash "${avvio//\\/\\\\}"
Icon=${icona//\\/\\\\}
Terminal=false
Categories=Office;
EOF
install -Dm755 -- "$provvisorio" "$menu" || errore 'Impossibile aggiornare il menu delle applicazioni.'

desktop=$(xdg-user-dir DESKTOP 2>/dev/null || true)
if [[ ! -d "$desktop" ]]; then
    desktop="$HOME/Desktop"
    if [[ ! -d "$desktop" ]]; then
        desktop="$HOME/Scrivania"
    fi
fi
if [[ -d "$desktop" && "$desktop" != "$HOME" ]]; then
    collegamento="$desktop/obsidian-portable.desktop"
    install -m755 -- "$menu" "$collegamento" || errore 'Impossibile scrivere sul Desktop.'
    gio set "$collegamento" metadata::trusted true 2>/dev/null || true
fi
printf 'Collegamento creato per: %s\n' "$dir"
