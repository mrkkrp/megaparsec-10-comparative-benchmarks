{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}

-- | "Bench.CSV" with Flatparse.
module Bench.CSV.Flatparse (parseCsv) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as B
import FlatParse.Basic

import Bench.CSV (Record)

parseCsv :: ByteString -> Either String [Record]
parseCsv input =
  case runParser (many record <* eof) input of
    OK r _ -> Right r
    _ -> Left "parse error"

record :: Parser () Record
record = (:) <$> field <*> many ($(char ',') *> field) <* eol
  where
    eol = $(char '\n') <|> $(string "\r\n")

field :: Parser () ByteString
field = quoted <|> unquoted
  where
    quoted = $(char '"') *> (B.concat <$> many chunk) <* $(char '"')
    chunk =
      byteStringOf (skipSome (other (/= '"'))) <|> ("\"" <$ $(string "\"\""))
    unquoted =
      byteStringOf . skipMany . other $ \c ->
        c /= ',' && c /= '"' && c /= '\n' && c /= '\r'
    other f = skipFusedSatisfy f (const True) (const True) (const True)
