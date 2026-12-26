{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (forM_)
import Data.ByteString (ByteString)
import Data.Scientific (Scientific)
import Test.Hspec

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
main = hspec $ do
  describe "CSV" $ do
    let parsers =
          [ ("Parsec", CSV.Parsec.parseCsv),
            ("Attoparsec", CSV.Attoparsec.parseCsv),
            ("Megaparsec", CSV.Megaparsec.parseCsv),
            ("Flatparse", CSV.Flatparse.parseCsv)
          ]
    forM_ parsers $ \(name, p) ->
      it name $ do
        Right records <- pure (p csvDocument)
        length records `shouldBe` 2000
        take 2 (drop 3 records)
          `shouldBe` [ ["something", "4", "yes", "here we go", "Meet me in Montauk, at the end."],
                       ["foo\" bar", "5", "", "here we go", "Meet me in Montauk, at the end."]
                     ]
        Right records `shouldBe` CSV.Megaparsec.parseCsv csvDocument
  describe "log" $ do
    let parsers =
          [ ("Parsec", Log.Parsec.parseLog),
            ("Attoparsec", Log.Attoparsec.parseLog),
            ("Megaparsec", Log.Megaparsec.parseLog),
            ("Flatparse", Log.Flatparse.parseLog)
          ]
    forM_ parsers $ \(name, p) ->
      it name $ do
        Right entries <- pure (p logDocument)
        length entries `shouldBe` 2000
        take 2 (drop 1 entries)
          `shouldBe` [ LogEntry (Timestamp 2013 6 2 1 1 7) (IP 1 3 7 11) Keyboard,
                       LogEntry (Timestamp 2013 6 3 2 2 14) (IP 2 6 14 22) Monitor
                     ]
        Right entries `shouldBe` Log.Megaparsec.parseLog logDocument
  describe "JSON" $ do
    let parsers =
          [ ("Parsec", Json.Parsec.parseJson),
            ("Attoparsec", Json.Attoparsec.parseJson),
            ("Megaparsec", Json.Megaparsec.parseJson),
            ("Flatparse", Json.Flatparse.parseJson)
          ]
    forM_ parsers $ \(name, p) ->
      describe name $ do
        it "parses the document" $ do
          Right (Array objects) <- pure (p jsonDocument)
          length objects `shouldBe` 1000
          take 1 objects
            `shouldBe` [ Object
                           [ ("id", Number 1),
                             ("name", String "café 1"),
                             ("price", Number 1.25),
                             ("delta", Number (-1e-3)),
                             ("tags", Array [String "alpha", String "beta", String "1"]),
                             ("active", Bool False),
                             ("parent", Null),
                             ("note", String "a \"quoted\" word, a \\ backslash, and é\n")
                           ]
                       ]
          Right (Array objects)
            `shouldBe` Json.Megaparsec.parseJson jsonDocument
        forM_ numbers $ \(input, n) ->
          it ("parses the number " <> show input) $
            p input `shouldBe` Right (Number n)
        it "parses empty containers and white space" $
          p " { \"a\" : [ ] ,\t\"b\":{}\r\n} "
            `shouldBe` Right (Object [("a", Array []), ("b", Object [])])
        it "rejects a missing colon" $
          p "{\"a\" 1}" `shouldSatisfy` either (const True) (const False)

numbers :: [(ByteString, Scientific)]
numbers =
  [ ("0", 0),
    ("-0", 0),
    ("42", 42),
    ("-7", -7),
    ("3.25", 3.25),
    ("-12.5e+3", -12500),
    ("6E2", 600),
    ("1.5e-2", 0.015)
  ]
