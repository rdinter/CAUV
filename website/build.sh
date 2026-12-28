#!/usr/bin/env bash
# Build the website into website/_site/. Run it from anywhere:
#
#   bash website/build.sh
#
# Then look at it with: python3 -m http.server --directory website/_site
#
# It copies the pages into website/_build/ and turns them into web pages there.
#  Building them where they are would change how the pipeline makes the .md
#  pages from the .qmd ones. No R is needed, because the .md pages already have
#  the tables and charts. It needs Quarto (on the PATH, or in QUARTO_PATH).

set -euo pipefail

cd "$(dirname "$0")/.."
export CAUV_REPO="$PWD"
quarto="${QUARTO_PATH:-quarto}"
build=website/_build

rm -rf website/_site "$build"
mkdir -p "$build/3-proj" "$build/4-presentations"

# Every page at the top of the repository, apart from the guide for AI agents.
#  README.md is the main page.
cp ./*.md "$build"
rm "$build/AGENTS.md"
mv "$build/README.md" "$build/index.md"
cp website/{_quarto.yml,website.lua,dark.scss,style.css,404.md} "$build"

# The heading on the first line of a page becomes the page's title, which the browser
#  tab and the search results show
for page in "$build"/*.md; do
  # The figures have their "Figure 1:" already, so don't let Quarto see a
  #  figure's name and add another
  sed -i 's/<div id="fig-/<div id="figure-/' "$page"
  [ "$page" = "$build/index.md" ] && continue
  sed -i '1s/^# \(.*\)$/---\ntitle: "\1"\n---/' "$page"
done

# What the pages show, and the talks
cp -r ./*_files assets "$build"
cp -r 3-proj/figures "$build/3-proj"
cp 4-presentations/*.{html,pdf} "$build/4-presentations"

"$quarto" render "$build"

# Quarto copies only the files it finds in the pages. Add the ones that the
#  soil lookup reads, and the talks as they are.
mkdir -p "$build/_site/4-presentations"
cp -r assets "$build/_site"
cp 4-presentations/*.{html,pdf} "$build/_site/4-presentations"

mv "$build/_site" website/_site
rm -r "$build"
echo "The website is in website/_site/"
