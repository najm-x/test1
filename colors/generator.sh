#!/usr/bin/env bash
# generate_colors.sh
# Generates 1000 chained "color scripts" + end.sh
#
# Usage:
#   BASE_URL="https://your.host/scripts" OUT_DIR=./scripts ./generate_colors.sh
#
# The URL for a script is: BASE_URL + <color_name>.sh
# (If your server strips ".sh", set EXT="" below.)

set -euo pipefail

BASE_URL="${BASE_URL:-https://raw.githubusercontent.com/najm-x/test1/refs/heads/main/scripts}"
OUT_DIR="${OUT_DIR:-./scripts}"
EXT=".sh"          # change to "" if your server serves files without extension

mkdir -p "$OUT_DIR"

# ---------------------------------------------------------------
# 50 modifiers x 20 base colors = 1000 unique color names
# ---------------------------------------------------------------
MODIFIERS=(
  light dark pale deep vivid bright soft muted pastel neon
  dusty faded rich warm cool icy fiery electric royal antique
  misty smoky pearly silky velvet honey amber copper silver golden
  crimson coral salmon lavender lilac mint jade turquoise azure
  cobalt sapphire emerald forest moss sand clay rose peach plum wine
)

BASES=(
  red orange yellow green blue indigo violet purple pink brown
  black white gray teal cyan magenta lime olive maroon navy
)

# ---------------------------------------------------------------
# The 50-line story (same in every color script)
# ---------------------------------------------------------------
STORY=$(cat <<'EOF'
In a quiet town where the streets were painted with the colors of memory, there lived a girl named Iris.
Every morning she would walk to the edge of the sea and watch the horizon change its hue.
She carried a small notebook filled with names of colors she had never seen.
Her grandmother had told her that every color holds a story waiting to be told.
Iris believed her, and she spent her days collecting stories from the light.
One day, a traveler arrived carrying a lantern that glowed with an unknown shade.
He said the color had no name, and that it was up to her to give it one.
Iris looked into the lantern and saw something between dawn and dusk.
It was neither warm nor cold, neither loud nor quiet.
She closed her eyes and listened to the color, as her grandmother had taught her.
It hummed like a distant river and whispered like wind through tall grass.
She wrote down the first word that came to her: "remember."
The traveler smiled and told her that names have power.
That night Iris dreamed of a city where every building was a different shade.
The streets were rivers of light, and the people spoke in colors instead of words.
She woke with a start, her notebook open on her chest.
On the page was a color she did not remember painting.
She decided to follow it, and she packed her bag with brushes and paper.
The road out of town was long and wound through fields of wildflowers.
Each flower seemed to lean toward her as she passed, as if sharing a secret.
She stopped at a small village where the houses were painted in shades of green.
An old woman there told her about a mountain where colors are born.
"Climb it," she said, "and you will find the source of every hue."
Iris climbed for three days, resting under trees that glowed at night.
On the third day she reached a cave filled with light that had no source.
Inside, colors dripped from the ceiling like rain and pooled on the floor.
She dipped her brush into a pool of something that looked like memory itself.
She painted the color onto a blank page, and the page began to breathe.
The color spread across the paper, forming shapes and faces she knew.
She saw her grandmother, young and laughing, in a dress of that nameless shade.
She saw the traveler, the old woman, and the fields of wildflowers.
She understood then that colors are not just light, but time made visible.
She painted until her hands ached and her heart felt full.
When she finished, the cave was empty and the light had gone.
She walked back down the mountain carrying a single page.
The village was gone, and the fields were covered in snow.
But the page in her hands was warm and bright.
She returned to her town at the edge of the sea and opened a small shop.
People came from everywhere to see the color she had brought back.
They asked its name, and she told them it was called "home."
Some said it looked like sunset, others like the inside of a shell.
But everyone who saw it remembered something they had lost.
Iris painted more colors, each one from a story she had collected.
She never named them the same way twice.
Years later, a child came to her shop and asked where colors come from.
Iris smiled and handed the child a brush.
"They come from the places you have been," she said, "and the places you still carry."
The child painted a color that no one had ever seen.
And for a moment, the whole town glowed with it.
That is the story of every color, and it is the same story told again and again.
EOF
)

story_lines=$(printf '%s\n' "$STORY" | wc -l)
if (( story_lines != 50 )); then
  echo "warning: story is ${story_lines} lines, expected 50" >&2
fi

# ---------------------------------------------------------------
# Build the ordered list of color names (1000 entries)
# ---------------------------------------------------------------
NAMES=()
for m in "${MODIFIERS[@]}"; do
  for b in "${BASES[@]}"; do
    NAMES+=("${m}_${b}")
  done
done

TOTAL=${#NAMES[@]}   # 50 * 20 = 1000
echo "Generating ${TOTAL} color scripts into ${OUT_DIR} ..."

# ---------------------------------------------------------------
# Emit one script per color
# ---------------------------------------------------------------
for ((i = 0; i < TOTAL; i++)); do
  name="${NAMES[$i]}"

  # deterministic pseudo-random hex, unique per index
  hex=$(printf '#%06x' $(( ((i + 1) * 2654435761) % 16777216 )))

  if (( i + 1 < TOTAL )); then
    next="${NAMES[$((i + 1))]}${EXT}"
  else
    next="end.sh"
  fi

  outfile="${OUT_DIR}/${name}${EXT}"

  cat > "$outfile" <<SCRIPT
#!/usr/bin/env bash
set -euo pipefail

COLOR_NAME="${name}"
COLOR_HEX="${hex}"

echo "==============================================="
echo "  Color : \${COLOR_NAME}"
echo "  Hex   : \${COLOR_HEX}"
echo "==============================================="
echo

cat <<'STORY_EOF'
${STORY}
STORY_EOF

echo
echo "[\${COLOR_NAME}] handing off to the next color ..."

BASE_URL="\${BASE_URL:-${BASE_URL}}"
NEXT_FILE="${next}"

fetch_and_run() {
  local url="\$1"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "\$url" | bash
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "\$url" | bash
  else
    echo "error: need curl or wget on PATH" >&2
    exit 1
  fi
}

fetch_and_run "\${BASE_URL}/\${NEXT_FILE}"
SCRIPT

  chmod +x "$outfile"

  if (( i % 100 == 0 )); then
    echo "  ... ${i}/${TOTAL}"
  fi
done

# ---------------------------------------------------------------
# end.sh — terminates the chain
# ---------------------------------------------------------------
cat > "${OUT_DIR}/end.sh" <<'ENDSCRIPT'
#!/usr/bin/env bash
set -euo pipefail

echo "==============================================="
echo "  End of the chain."
echo "  All 1000 colors have been painted, named,"
echo "  and remembered."
echo "==============================================="
ENDSCRIPT

chmod +x "${OUT_DIR}/end.sh"

echo "Done. Wrote ${TOTAL} color scripts + end.sh to ${OUT_DIR}."
echo "Serve them with:  (cd ${OUT_DIR} && python3 -m http.server 8000)"
echo "Then run:         BASE_URL=http://localhost:8000 bash ${OUT_DIR}/${NAMES[0]}${EXT}"