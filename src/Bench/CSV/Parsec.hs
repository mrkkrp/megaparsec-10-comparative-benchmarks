-- | "Bench.CSV" with Parsec.
module Bench.CSV.Parsec (parseCsv) where

import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.ByteString.Char8 qualified as B8
import Text.Parsec
import Text.Parsec.ByteString (Parser)

import Bench.CSV (Record)

parseCsv :: ByteString -> Either String [Record]
parseCsv = first show . parse (many record <* eof) ""

record :: Parser Record
record = field `sepBy1` char ',' <* endOfLine

field :: Parser ByteString
field = quoted <|> unquoted
  where
    quoted = between (char '"') (char '"') (B8.pack <$> many quotedChar)
    quotedChar = noneOf "\"" <|> try ('"' <$ string "\"\"")
    unquoted = B8.pack <$> many (noneOf ",\"\r\n")
