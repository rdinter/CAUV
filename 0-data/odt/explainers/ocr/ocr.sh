#!/bin/bash
# Usage: ocr.sh YEAR WORKDIR   (run from the repository root)
# OCR one explainer: render pages at 300 dpi, tesseract with layout kept
y=$1; S=$2; f="0-data/odt/explainers/Explanation of $y calculations.pdf"
mkdir -p $S/$y; pdftoppm -r 300 -gray -png "$f" $S/$y/p
out=0-data/odt/explainers/ocr/$y.txt; : > $out
for img in $(ls $S/$y/p-*.png | sort -V); do
  n=$(basename $img .png | sed 's/p-0*//')
  echo "===== PAGE $n =====" >> $out
  OMP_THREAD_LIMIT=1 tesseract $img - --psm 6 -c preserve_interword_spaces=1 2>/dev/null >> $out
done
