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
    <$> field
    <* char 32
    <*> field
    <* char 32
    <*> field
    <* char 32
    <*> timestamp
    <* char 32
    <*> request
    <* char 32
    <*> L.decimal
    <* char 32
    <*> size
    <* char 10
  where
    field = takeWhile1P Nothing (/= 32)
    request = between (char 34) (char 34) (takeWhileP Nothing (/= 34))
    size = Just <$> L.decimal <|> Nothing <$ char 45

timestamp :: Parser Timestamp
timestamp =
  between (char 91) (char 93) $
    Timestamp
      <$> L.decimal
      <* char 47
      <*> month
      <* char 47
      <*> L.decimal
      <* char 58
      <*> L.decimal
      <* char 58
      <*> L.decimal
      <* char 58
      <*> L.decimal
      <* char 32
      <*> zone
  where
    month = choice (zipWith (\n m -> n <$ string m) [1 ..] months)
    zone = do
      sign <- 1 <$ char 43 <|> (-1) <$ char 45
      hhmm <- L.decimal
      pure (sign * (hhmm `div` 100 * 60 + hhmm `rem` 100))

months :: [ByteString]
months =
  [ "Jan",
    "Feb",
    "Mar",
    "Apr",
    "May",
    "Jun",
    "Jul",
    "Aug",
    "Sep",
    "Oct",
    "Nov",
    "Dec"
  ]
