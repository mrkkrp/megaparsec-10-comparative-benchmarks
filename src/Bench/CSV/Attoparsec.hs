{-# LANGUAGE OverloadedStrings #-}

-- | "Bench.CSV" with Attoparsec.
module Bench.CSV.Attoparsec (parseCsv) where

import Control.Applicative (many, (<|>))
import Data.Attoparsec.ByteString qualified as A
import Data.Attoparsec.ByteString.Char8 qualified as A8
import Data.ByteString (ByteString)
import Data.ByteString qualified as B

import Bench.CSV (Record)

parseCsv :: ByteString -> Either String [Record]
parseCsv = A.parseOnly (many record <* A.endOfInput)

record :: A.Parser Record
record = field `A.sepBy1` A.word8 44 <* A8.endOfLine

field :: A.Parser ByteString
field = quoted <|> unquoted
  where
    quoted = A.word8 34 *> (B.concat <$> many chunk) <* A.word8 34
    chunk = A.takeWhile1 (/= 34) <|> ("\"" <$ A.string "\"\"")
    unquoted = A.takeWhile (\w -> w /= 44 && w /= 34 && w /= 10 && w /= 13)
