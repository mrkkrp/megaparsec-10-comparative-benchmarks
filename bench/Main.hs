module Main (main) where

import Control.DeepSeq (NFData)
import Data.ByteString (ByteString)
import Data.ByteString qualified as B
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
    [ bgroup "CSV" $
        documents
          csvDocuments
          [ ("Parsec", CSV.Parsec.parseCsv),
            ("Attoparsec", CSV.Attoparsec.parseCsv),
            ("Megaparsec", CSV.Megaparsec.parseCsv),
            ("Flatparse", CSV.Flatparse.parseCsv)
          ],
      bgroup "Log" $
        documents
          logDocuments
          [ ("Parsec", Log.Parsec.parseLog),
            ("Attoparsec", Log.Attoparsec.parseLog),
            ("Megaparsec", Log.Megaparsec.parseLog),
            ("Flatparse", Log.Flatparse.parseLog)
          ],
      bgroup "JSON" $
        documents
          jsonDocuments
          [ ("Parsec", Json.Parsec.parseJson),
            ("Attoparsec", Json.Attoparsec.parseJson),
            ("Megaparsec", Json.Megaparsec.parseJson),
            ("Flatparse", Json.Flatparse.parseJson)
          ]
    ]

-- | A group per document, with a benchmark per parser.
documents ::
  NFData a =>
  [(String, FilePath)] ->
  [(String, ByteString -> a)] ->
  [Benchmark]
documents docs parsers =
  [ env (B.readFile path) $ \input ->
      bgroup name [bench label (nf p input) | (label, p) <- parsers]
  | (name, path) <- docs
  ]
