{-# LANGUAGE OverloadedStrings #-}

-- | "Bench.Log" with Megaparsec.
module Bench.Log.Megaparsec (parseLog) where

import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.Void (Void)
import Text.Megaparsec
import Text.Megaparsec.Byte
import Text.Megaparsec.Byte.Lexer qualified as L

import Bench.Log

type Parser = Parsec Void ByteString

parseLog :: ByteString -> Either String [LogEntry]
parseLog = first errorBundlePretty . parse (many entry <* eof) ""

entry :: Parser LogEntry
entry =
  LogEntry
    <$> timestamp
    <* char 32
    <*> ip
    <* char 32
    <*> product'
    <* char 10

timestamp :: Parser Timestamp
timestamp =
  Timestamp
    <$> L.decimal
    <* char 45
    <*> L.decimal
    <* char 45
    <*> L.decimal
    <* char 32
    <*> L.decimal
    <* char 58
    <*> L.decimal
    <* char 58
    <*> L.decimal

ip :: Parser IP
ip =
  IP
    <$> L.decimal
    <* char 46
    <*> L.decimal
    <* char 46
    <*> L.decimal
    <* char 46
    <*> L.decimal

product' :: Parser Product
product' =
  choice
    [ Mouse <$ string "mouse",
      Keyboard <$ string "keyboard",
      Monitor <$ string "monitor",
      Speakers <$ string "speakers"
    ]
