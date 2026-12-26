{-# LANGUAGE OverloadedStrings #-}

-- | "Bench.Log" with Attoparsec.
module Bench.Log.Attoparsec (parseLog) where

import Control.Applicative (many, (<|>))
import Data.Attoparsec.ByteString qualified as A
import Data.Attoparsec.ByteString.Char8 qualified as A8
import Data.ByteString (ByteString)

import Bench.Log

parseLog :: ByteString -> Either String [LogEntry]
parseLog = A.parseOnly (many entry <* A.endOfInput)

entry :: A.Parser LogEntry
entry =
  LogEntry
    <$> timestamp
    <* A.word8 32
    <*> ip
    <* A.word8 32
    <*> product'
    <* A.word8 10

timestamp :: A.Parser Timestamp
timestamp =
  Timestamp
    <$> A8.decimal
    <* A.word8 45
    <*> A8.decimal
    <* A.word8 45
    <*> A8.decimal
    <* A.word8 32
    <*> A8.decimal
    <* A.word8 58
    <*> A8.decimal
    <* A.word8 58
    <*> A8.decimal

ip :: A.Parser IP
ip =
  IP
    <$> A8.decimal
    <* A.word8 46
    <*> A8.decimal
    <* A.word8 46
    <*> A8.decimal
    <* A.word8 46
    <*> A8.decimal

product' :: A.Parser Product
product' =
  (Mouse <$ A.string "mouse")
    <|> (Keyboard <$ A.string "keyboard")
    <|> (Monitor <$ A.string "monitor")
    <|> (Speakers <$ A.string "speakers")
