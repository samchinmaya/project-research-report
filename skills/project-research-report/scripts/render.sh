#!/usr/bin/env bash
# Print an HTML report to PDF with a headless Chromium-based browser.
# Usage: render.sh <input.html> <output.pdf>
set -euo pipefail

if [ $# -ne 2 ]; then
  echo "usage: render.sh <input.html> <output.pdf>" >&2
  exit 2
fi

in="$1"
out="$2"
[ -f "$in" ] || { echo "input not found: $in" >&2; exit 2; }

candidates=(
  "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
  "/Applications/Chromium.app/Contents/MacOS/Chromium"
  "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"
  "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser"
  google-chrome google-chrome-stable chromium chromium-browser microsoft-edge brave-browser
  "/c/Program Files/Google/Chrome/Application/chrome.exe"
  "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
)

browser=""
for c in "${candidates[@]}"; do
  if [ -x "$c" ]; then browser="$c"; break; fi
  if command -v "$c" >/dev/null 2>&1; then browser="$(command -v "$c")"; break; fi
done
[ -n "$browser" ] || { echo "no Chrome, Chromium, Edge or Brave found; open the HTML in a browser and print to PDF instead" >&2; exit 1; }

mkdir -p "$(dirname "$out")"
abs_in="$(cd "$(dirname "$in")" && pwd)/$(basename "$in")"
abs_out="$(cd "$(dirname "$out")" && pwd)/$(basename "$out")"

"$browser" --headless=new --disable-gpu --no-pdf-header-footer \
  --print-to-pdf="$abs_out" "file://$abs_in" >/dev/null 2>&1

[ -s "$abs_out" ] || { echo "PDF was not created" >&2; exit 1; }
echo "wrote $abs_out"

if [ "$(uname)" = "Darwin" ] && command -v swift >/dev/null 2>&1; then
  swift -e "import PDFKit; if let d = PDFDocument(url: URL(fileURLWithPath: \"$abs_out\")) { print(\"pages \\(d.pageCount)\") }" 2>/dev/null || true
elif command -v pdfinfo >/dev/null 2>&1; then
  pdfinfo "$abs_out" | grep -i '^pages' || true
fi
