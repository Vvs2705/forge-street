#!/bin/bash
# luxos_prazo29.sh [id...] : folhas estaticas dos 15 luxos dos distritos 2-6 a partir das malhas do lote do prazo do Tripo
# (docs/LOTE_PRAZO_29.md, arte/tripo/_prazo29/<id>/<id>_malha_v01.glb, fora do git). luxo_prep.py poe a malha na medida do jogo
# (altura h ou maior lado da planta w, em metros) e o render_sprites.py tira 1 direcao, celula 256 (como os props estaticos).
# Saida: client/Assets/_FS/Resources/Sprites/<id>/ (Static.png + meta.json); o contact.png vai para client/Builds/sprites_contact/luxo_<id>.png.
# Um render por vez (PC de 7,7 GB). Imprime OK ou FALHOU por folha.
set -u
B="${BLENDER:-/c/Program Files/Blender Foundation/Blender 5.2/blender.exe}"
T="$(cd "$(dirname "$0")" && pwd)"
C="$(dirname "$T")"
A="${ARTE:-$C/../arte}"
[ -d "$A/tripo/_prazo29" ] || A="$C/../../../forge-street/arte"   # worktree em _temp_claude: arte/ do checkout principal
S="$C/Assets/_FS/Resources/Sprites"
TMP="${TEMP:-/tmp}/fs_luxos"
mkdir -p "$TMP" "$C/Builds/sprites_contact"

# id eixo metros (WorldView.LuxoDistrito diz onde cada um fica)
TABELA="
estandartes_armeiro h 2.6
rua_calcada w 2.2
manequins h 1.9
fachada_dourada w 3.0
lanternas_rua h 2.6
fonte_bairro w 2.0
flamulas_reais h 2.8
portao_real w 3.0
torre_relogio h 4.0
vitrais h 2.5
runas_piso w 2.4
observatorio h 3.6
vitral_forja h 2.8
praca_sinos w 3.0
estatua_heroi h 2.8
"

job() {
    local id=$1 eixo=$2 m=$3 glb="$A/tripo/_prazo29/$1/$1_malha_v01.glb" log="$TMP/$1.log"
    [ -f "$glb" ] || { echo "FALHOU $id (sem $glb)"; return; }
    "$B" -b --factory-startup --python-exit-code 1 --python "$T/luxo_prep.py" -- "$(cygpath -m "$glb")" "$(cygpath -m "$TMP/$id.glb")" "$eixo" "$m" > "$log" 2>&1 \
        || { echo "FALHOU $id (prep, $log)"; return; }
    "$B" -b --factory-startup --python-exit-code 1 --python "$T/render_sprites.py" -- --model "$(cygpath -m "$TMP/$id.glb")" \
        --out "$(cygpath -m "$S/$id")" --dirs 1 --size 256 >> "$log" 2>&1
    [ -f "$S/$id/contact.png" ] && mv -f "$S/$id/contact.png" "$C/Builds/sprites_contact/luxo_$id.png"   # conferencia fica fora de Resources
    if grep -q SPRITES_OK "$log"; then echo "OK $id $(grep -o 'LUXO_PREP_OK.*' "$log" | cut -d' ' -f3-)"; else echo "FALHOU $id ($log)"; tail -3 "$log"; fi
}

if [ $# -eq 0 ]; then set -- $(echo "$TABELA" | awk 'NF {print $1}'); fi
for id in "$@"; do
    linha=$(echo "$TABELA" | awk -v i="$id" '$1 == i')
    [ -n "$linha" ] || { echo "FALHOU $id (fora da tabela)"; continue; }
    job $linha
done
