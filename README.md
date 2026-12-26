# Megaparsec 10 comparative benchmarks

The same three parsers—CSV, a web server log, and JSON—written with
[Parsec][parsec], [Attoparsec][attoparsec], [Megaparsec][megaparsec], and
[Flatparse][flatparse], to compare how fast they run and how much they
allocate.

## Rules

* Each parser is written the way its library is meant to be used rather
  than translated from another library: Parsec collects characters with
  `many` and needs `try` where alternatives share a prefix, Attoparsec and
  Megaparsec take runs of bytes with `takeWhile`, and Flatparse dispatches on
  keywords with `switch`. JSON values are chosen by their first byte in all
  four, as [aeson][aeson] does.
* All four read the same strict `ByteString` and produce the same values
  (`src/Bench/CSV.hs`, `src/Bench/Log.hs`, and `src/Bench/Json.hs` define
  them). The test suite checks that the four agree on the documents and on
  edge cases such as negative numbers, escapes, and white space.
* The documents are real (see [Data](#data)): 86,603 records of airport
  codes (8.8 MB of CSV, with quoted fields that contain commas, doubled
  quotes, empty fields, and names in many scripts); the first 30,000 lines
  of the access log of NASA's web server in July 1995 (3.3 MB in the Common
  Log Format, with requests that lack a protocol or contain spaces and
  responses of unrecorded size); and the three documents of
  [nativejson-benchmark][nativejson-benchmark]: `twitter.json` (0.6 MB,
  mostly strings in many scripts), `canada.json` (2.2 MB, mostly
  floating-point numbers), and `citm_catalog.json` (1.7 MB, mostly objects
  and integers).
* Every package is compiled with `-O2`, see `cabal.project`.

## Running

`fetch-data.sh` downloads the documents into `data/` and checks them
against `sha256sums`:

```console
$ ./fetch-data.sh
$ cabal test
$ cabal bench --benchmark-options='--csv results.csv --stdev 1'
```

## Results

Mean time and bytes allocated per document, measured with
[tasty-bench][tasty-bench] (`results.csv`):

| | Parsec | Attoparsec | Megaparsec | Flatparse |
|---|---:|---:|---:|---:|
| Airport codes, time | 1.18 s | 239 ms | 147 ms | 98.6 ms |
| Airport codes, allocated | 4.36 GB | 600 MB | 448 MB | 203 MB |
| NASA access log, time | 385 ms | 35.1 ms | 19.7 ms | 8.62 ms |
| NASA access log, allocated | 1.63 GB | 149 MB | 97.7 MB | 27.2 MB |
| twitter.json, time | 50.5 ms | 6.20 ms | 6.03 ms | 2.07 ms |
| twitter.json, allocated | 306 MB | 32.1 MB | 30.6 MB | 4.84 MB |
| canada.json, time | 254 ms | 56.1 ms | 30.6 ms | 23.3 ms |
| canada.json, allocated | 1.50 GB | 225 MB | 187 MB | 91.3 MB |
| citm_catalog.json, time | 93.8 ms | 13.6 ms | 13.9 ms | 5.47 ms |
| citm_catalog.json, allocated | 783 MB | 71.9 MB | 74.4 MB | 12.3 MB |

GHC 9.14.2 on an AMD Ryzen AI 9 HX 370; Parsec 3.1.18.0, Attoparsec
0.14.4, Megaparsec at commit `6d8bc69` of its master branch (to become
10.0.0), and Flatparse 0.5.6.1.

The libraries do not report failures alike. Parsec and Megaparsec say where
parsing failed and what was expected, Megaparsec also quoting the offending
line; Attoparsec says what failed but not where; and the Flatparse parsers
here only say that parsing failed, since Flatparse leaves error messages to
its user.

## Data

* The airport codes come from [datasets/airport-codes][airport-codes],
  which is in the public domain under the [ODC-PDDL][odc-pddl].
* The access log comes from the [Internet Traffic Archive][ita], whose
  traces may be freely redistributed.
* `twitter.json`, `canada.json`, and `citm_catalog.json` come from
  [nativejson-benchmark][nativejson-benchmark], which is distributed under
  the MIT license.

## License

Copyright © 2026–present Mark Karpov

Distributed under BSD 3 clause license.

[parsec]: https://hackage.haskell.org/package/parsec
[attoparsec]: https://hackage.haskell.org/package/attoparsec
[megaparsec]: https://hackage.haskell.org/package/megaparsec
[flatparse]: https://hackage.haskell.org/package/flatparse
[aeson]: https://hackage.haskell.org/package/aeson
[tasty-bench]: https://hackage.haskell.org/package/tasty-bench
[nativejson-benchmark]: https://github.com/miloyip/nativejson-benchmark
[airport-codes]: https://github.com/datasets/airport-codes
[odc-pddl]: https://opendatacommons.org/licenses/pddl/
[ita]: https://ita.ee.lbl.gov/html/contrib/NASA-HTTP.html
