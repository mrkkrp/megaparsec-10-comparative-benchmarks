-- | "Bench.Log" with Parsec.
module Bench.Log.Parsec (parseLog) where

import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.Char (digitToInt)
import Text.Parsec
import Text.Parsec.ByteString (Parser)

import Bench.Log

parseLog :: ByteString -> Either String [LogEntry]
parseLog = first show . parse (many entry <* eof) ""

entry :: Parser LogEntry
entry =
  LogEntry
    <$> timestamp
    <* char ' '
    <*> ip
    <* char ' '
    <*> product'
    <* char '\n'

timestamp :: Parser Timestamp
timestamp =
  Timestamp
    <$> decimal
    <* char '-'
    <*> decimal
    <* char '-'
    <*> decimal
    <* char ' '
    <*> decimal
    <* char ':'
    <*> decimal
    <* char ':'
    <*> decimal

ip :: Parser IP
ip =
  IP
    <$> decimal
    <* char '.'
    <*> decimal
    <* char '.'
    <*> decimal
    <* char '.'
    <*> decimal

product' :: Parser Product
product' =
  choice
    [ Mouse <$ try (string "mouse"),
      Keyboard <$ string "keyboard",
      Monitor <$ string "monitor",
      Speakers <$ string "speakers"
    ]

decimal :: Num a => Parser a
decimal =
  foldl' (\n d -> n * 10 + fromIntegral (digitToInt d)) 0 <$> many1 digit
