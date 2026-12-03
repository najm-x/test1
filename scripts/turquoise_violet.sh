#!/usr/bin/env bash
set -euo pipefail

COLOR_NAME="turquoise_violet"
COLOR_HEX="#e0177b"

echo "==============================================="
echo "  Color : ${COLOR_NAME}"
echo "  Hex   : ${COLOR_HEX}"
echo "==============================================="
echo

cat <<'STORY_EOF'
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
STORY_EOF

echo
echo "[${COLOR_NAME}] handing off to the next color ..."

BASE_URL="${BASE_URL:-https://raw.githubusercontent.com/najm-x/test1/refs/heads/main/scripts}"
NEXT_FILE="turquoise_purple.sh"

fetch_and_run() {
  local url="$1"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" | bash
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$url" | bash
  else
    echo "error: need curl or wget on PATH" >&2
    exit 1
  fi
}

fetch_and_run "${BASE_URL}/${NEXT_FILE}"
