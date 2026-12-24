# OCR text of the scanned explainers

The 2009–2019 explainers in `../` are scanned images (2018 and 2019 have a poor text layer). These files are their text, read with Tesseract 5.5 in December 2026:

```sh
# from the repository root; needs poppler-utils (pdftoppm) and tesseract-ocr
for y in $(seq 2009 2019); do 0-data/odt/explainers/ocr/ocr.sh $y /tmp/ocr-pages; done
```

`ocr.sh` renders each page at 300 dpi in grayscale and runs `tesseract --psm 6` with interword spacing preserved. Each output file marks pages as `===== PAGE n =====`, numbered as in the PDF.

OCR misreads digits, most often in struck-through cells (the dropped high and low years in Exhibit C) and in table headers. Check any figure against the PDF page before relying on it. The findings from these files are on the [errata page](../../../../errata.md).
