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
* The documents are generated: 2000 CSV records (129 KB) with quoted fields,
  doubled quotes, empty fields, and mixed line endings; 2000 log lines
  (85 KB); and a JSON array of 1000 objects (192 KB) with escapes,
  negative numbers with exponents, nested arrays, and non-ASCII text.
* Every package is compiled with `-O2`, see `cabal.project`.

## Running

```console
$ cabal test
$ cabal bench --benchmark-options='--csv results.csv --stdev 1'
```

## Results

Mean time and bytes allocated per document, measured with
[tasty-bench][tasty-bench] (`results.csv`):

| | Parsec | Attoparsec | Megaparsec | Flatparse |
|---|---:|---:|---:|---:|
| CSV, time | 11.0 ms | 1.00 ms | 626 μs | 507 μs |
| CSV, allocated | 62.2 MB | 7.90 MB | 5.83 MB | 2.83 MB |
| Log, time | 7.94 ms | 711 μs | 231 μs | 185 μs |
| Log, allocated | 54.0 MB | 6.52 MB | 2.50 MB | 1.14 MB |
| JSON, time | 23.7 ms | 4.84 ms | 4.60 ms | 997 μs |
| JSON, allocated | 149 MB | 28.4 MB | 25.5 MB | 4.13 MB |

GHC 9.14.2 on an AMD Ryzen AI 9 HX 370; Parsec 3.1.18.0, Attoparsec
0.14.4, Megaparsec at commit `6d8bc69` of its master branch (to become
10.0.0), and Flatparse 0.5.6.1.

The libraries do not report failures alike. Parsec and Megaparsec say where
parsing failed and what was expected, Megaparsec also quoting the offending
line; Attoparsec says what failed but not where; and the Flatparse parsers
here only say that parsing failed, since Flatparse leaves error messages to
its user.

## License

Copyright © 2026–present Mark Karpov

Distributed under BSD 3 clause license.

[parsec]: https://hackage.haskell.org/package/parsec
[attoparsec]: https://hackage.haskell.org/package/attoparsec
[megaparsec]: https://hackage.haskell.org/package/megaparsec
[flatparse]: https://hackage.haskell.org/package/flatparse
[aeson]: https://hackage.haskell.org/package/aeson
[tasty-bench]: https://hackage.haskell.org/package/tasty-bench
