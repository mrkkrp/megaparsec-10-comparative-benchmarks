{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (forM_)
import Data.ByteString (ByteString)
import Data.ByteString qualified as B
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
  describe "CSV" $
    forM_ csvDocuments $ \(name, path) -> describe name $ do
      input <- runIO (B.readFile path)
      agree csvParsers input
      it "has the expected records" $ do
        Right records <- pure (CSV.Megaparsec.parseCsv input)
        length records `shouldBe` 86603
        records !! 1
          `shouldBe` [ "00A",
                       "heliport",
                       "Total RF Heliport",
                       "11",
                       "NA",
                       "US",
                       "US-PA",
                       "Bensalem",
                       "",
                       "",
                       "K00A",
                       "00A",
                       "40.070985, -74.933689"
                     ]
        records !! 2479
          `shouldBe` [ "26AR",
                       "small_airport",
                       "Fly \"N\" K Airport",
                       "400",
                       "NA",
                       "US",
                       "US-AR",
                       "Searcy",
                       "",
                       "",
                       "26AR",
                       "26AR",
                       "35.2154998779, -91.807800293"
                     ]
  describe "log" $
    forM_ logDocuments $ \(name, path) -> describe name $ do
      input <- runIO (B.readFile path)
      agree logParsers input
      it "has the expected entries" $ do
        Right entries <- pure (Log.Megaparsec.parseLog input)
        length entries `shouldBe` 30000
        take 1 entries
          `shouldBe` [ LogEntry
                         "199.72.81.55"
                         "-"
                         "-"
                         (Timestamp 1 7 1995 0 0 1 (-240))
                         "GET /history/apollo/ HTTP/1.0"
                         200
                         (Just 6245)
                     ]
        entries !! 50
          `shouldBe` LogEntry "dd15-062.compuserve.com" "-" "-" (Timestamp 1 7 1995 0 1 12 (-240)) "GET /news/sci.space.shuttle/archive/sci-space-shuttle-22-apr-1995-40.txt HTTP/1.0" 404 Nothing
        entries !! 1285
          `shouldBe` LogEntry
            "pipe6.nyc.pipeline.com"
            "-"
            "-"
            (Timestamp 1 7 1995 0 22 43 (-240))
            "GET /shuttle/missions/sts-71/movies/sts-71-mir-dock.mpg"
            200
            (Just 946425)
  describe "JSON" $ do
    forM_ jsonDocuments $ \(name, path) -> describe name $ do
      input <- runIO (B.readFile path)
      agree jsonParsers input
      it "is an object" $
        Json.Megaparsec.parseJson input
          `shouldSatisfy` either (const False) isObject
    it "has 100 statuses in twitter.json" $ do
      input <- B.readFile "data/twitter.json"
      Right (Object members) <- pure (Json.Megaparsec.parseJson input)
      fmap arrayLength (lookup "statuses" members) `shouldBe` Just 100
    forM_ jsonParsers $ \(name, p) ->
      describe name $ do
        forM_ numbers $ \(input, n) ->
          it ("parses the number " <> show input) $
            p input `shouldBe` Right (Number n)
        it "parses escapes" $
          p "\"a\\\"b\\\\c\\/d\\n\\u00e9\""
            `shouldBe` Right (String "a\"b\\c/d\n\233")
        it "parses empty containers and white space" $
          p " { \"a\" : [ ] ,\t\"b\":{}\r\n} "
            `shouldBe` Right (Object [("a", Array []), ("b", Object [])])
        it "rejects a missing colon" $
          p "{\"a\" 1}" `shouldSatisfy` either (const True) (const False)

-- | Check that every parser succeeds and gives the same result as the first
-- one.
agree ::
  (Eq a, Show a) =>
  [(String, ByteString -> Either String a)] -> ByteString -> Spec
agree parsers input =
  forM_ (zip parsers (cycle (take 1 parsers))) $ \((name, p), (_, reference)) ->
    it (name <> " agrees with the others") $ do
      p input `shouldSatisfy` either (const False) (const True)
      p input `shouldBe` reference input

csvParsers :: [(String, ByteString -> Either String [Record])]
csvParsers =
  [ ("Megaparsec", CSV.Megaparsec.parseCsv),
    ("Parsec", CSV.Parsec.parseCsv),
    ("Attoparsec", CSV.Attoparsec.parseCsv),
    ("Flatparse", CSV.Flatparse.parseCsv)
  ]

logParsers :: [(String, ByteString -> Either String [LogEntry])]
logParsers =
  [ ("Megaparsec", Log.Megaparsec.parseLog),
    ("Parsec", Log.Parsec.parseLog),
    ("Attoparsec", Log.Attoparsec.parseLog),
    ("Flatparse", Log.Flatparse.parseLog)
  ]

jsonParsers :: [(String, ByteString -> Either String Value)]
jsonParsers =
  [ ("Megaparsec", Json.Megaparsec.parseJson),
    ("Parsec", Json.Parsec.parseJson),
    ("Attoparsec", Json.Attoparsec.parseJson),
    ("Flatparse", Json.Flatparse.parseJson)
  ]

isObject :: Value -> Bool
isObject (Object _) = True
isObject _ = False

arrayLength :: Value -> Int
arrayLength (Array xs) = length xs
arrayLength _ = -1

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
