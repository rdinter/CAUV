# ODT's yearly CAUV explainers

Each year the Ohio Department of Taxation (ODT) publishes an "Explanation of the Calculation of Values" with its CAUV soil tables. These are ODT's PDFs for tax years 2009 to 2026, downloaded by [0-odt-explanations.R](../../0-odt-explanations.R).

| Tax year | PDF | Text |
|---:|---|---|
| 2026 | [Explanation of 2026 calculations](Explanation%20of%202026%20calculations.pdf) | [text](text/2026.txt) |
| 2025 | [Explanation of 2025 calculations](Explanation%20of%202025%20calculations.pdf) | [text](text/2025.txt) |
| 2024 | [Explanation of 2024 calculations](Explanation%20of%202024%20calculations.pdf) | [text](text/2024.txt) |
| 2023 | [Explanation of 2023 calculations](Explanation%20of%202023%20calculations.pdf) | [text](text/2023.txt) |
| 2022 | [Explanation of 2022 calculations](Explanation%20of%202022%20calculations.pdf) | [text](text/2022.txt) |
| 2021 | [Explanation of 2021 calculations](Explanation%20of%202021%20calculations.pdf) | [text](text/2021.txt) |
| 2020 | [Explanation of 2020 calculations](Explanation%20of%202020%20calculations.pdf) | [text](text/2020.txt) |
| 2019 | [Explanation of 2019 calculations](Explanation%20of%202019%20calculations.pdf) | [text](ocr/2019.txt) |
| 2018 | [Explanation of 2018 calculations](Explanation%20of%202018%20calculations.pdf) | [text](ocr/2018.txt) |
| 2017 | [Explanation of 2017 calculations](Explanation%20of%202017%20calculations.pdf) | [text](ocr/2017.txt) |
| 2016 | [Explanation of 2016 calculations](Explanation%20of%202016%20calculations.pdf) | [text](ocr/2016.txt) |
| 2015 | [Explanation of 2015 calculations](Explanation%20of%202015%20calculations.pdf) | [text](ocr/2015.txt) |
| 2014 | [Explanation of 2014 calculations](Explanation%20of%202014%20calculations.pdf) | [text](ocr/2014.txt) |
| 2013 | [Explanation of 2013 calculations](Explanation%20of%202013%20calculations.pdf) | [text](ocr/2013.txt) |
| 2012 | [Explanation of 2012 calculations](Explanation%20of%202012%20calculations.pdf) | [text](ocr/2012.txt) |
| 2011 | [Explanation of 2011 calculations](Explanation%20of%202011%20calculations.pdf) | [text](ocr/2011.txt) |
| 2010 | [Explanation of 2010 calculations](Explanation%20of%202010%20calculations.pdf) | [text](ocr/2010.txt) |
| 2009 | [Explanation of 2009 calculations](Explanation%20of%202009%20calculations.pdf) | [text](ocr/2009.txt) |

The 2009–2019 PDFs are scanned images. Their text was read with OCR, which misreads digits, so check any figure against the PDF. The text of the later PDFs is their own, saved by `0-odt-explanations.R`. See the [OCR notes](ocr/README.md).

Errors found in these documents are listed on the [errata page](../../../errata.md). [0-odt-values.R](../../0-odt-values.R) reads the figures ODT used each year from the text files and writes [odt_values_used.csv](../odt_values_used.csv).
