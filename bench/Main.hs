module Main (main) where

import Test.Tasty.Bench

import Bench.CSV
import Bench.CSV.Attoparsec qualified as CSV.Attoparsec
import Bench.CSV.Flatparse qualified as CSV.Flatparse
import Bench.CSV.Megaparsec qualified as CSV.Megaparsec
import Bench.CSV.Parsec qualified as CSV.Parsec
import Bench.Json
import Bench.Json.Attoparsec qualified as Json.Attoparsec
import Bench.Json.Flatparse qualified as Json.Flatparse
import Bench.Json.Megaparsec qualified as Json.Megaparsec
import Bench.Json.Parsec qualified as Json.Parsec
import Bench.Log
import Bench.Log.Attoparsec qualified as Log.Attoparsec
import Bench.Log.Flatparse qualified as Log.Flatparse
import Bench.Log.Megaparsec qualified as Log.Megaparsec
import Bench.Log.Parsec qualified as Log.Parsec

main :: IO ()
main =
  defaultMain
    [ env (pure csvDocument) $ \input ->
        bgroup
          "CSV"
          [ bench "Parsec" (nf CSV.Parsec.parseCsv input),
            bench "Attoparsec" (nf CSV.Attoparsec.parseCsv input),
            bench "Megaparsec" (nf CSV.Megaparsec.parseCsv input),
            bench "Flatparse" (nf CSV.Flatparse.parseCsv input)
          ],
      env (pure logDocument) $ \input ->
        bgroup
          "Log"
          [ bench "Parsec" (nf Log.Parsec.parseLog input),
            bench "Attoparsec" (nf Log.Attoparsec.parseLog input),
            bench "Megaparsec" (nf Log.Megaparsec.parseLog input),
            bench "Flatparse" (nf Log.Flatparse.parseLog input)
          ],
      env (pure jsonDocument) $ \input ->
        bgroup
          "JSON"
          [ bench "Parsec" (nf Json.Parsec.parseJson input),
            bench "Attoparsec" (nf Json.Attoparsec.parseJson input),
            bench "Megaparsec" (nf Json.Megaparsec.parseJson input),
            bench "Flatparse" (nf Json.Flatparse.parseJson input)
          ]
    ]
