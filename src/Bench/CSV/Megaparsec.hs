{-# LANGUAGE OverloadedStrings #-}

-- | "Bench.CSV" with Megaparsec.
module Bench.CSV.Megaparsec (parseCsv) where

import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.ByteString qualified as B
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Byte

import Bench.CSV (Record)

type Parser = Parsec Void ByteString

parseCsv :: ByteString -> Either String [Record]
parseCsv = first errorBundlePretty . parse (many record <* eof) ""

record :: Parser Record
record = field `sepBy1` char 44 <* eol

field :: Parser ByteString
field = quoted <|> unquoted
  where
    quoted = between (char 34) (char 34) (B.concat <$> many piece)
    piece = takeWhile1P Nothing (/= 34) <|> ("\"" <$ string "\"\"")
    unquoted =
      takeWhileP Nothing (\w -> w /= 44 && w /= 34 && w /= 10 && w /= 13)
