-- | "Bench.Log" with Parsec.
module Bench.Log.Parsec (parseLog) where

import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.ByteString.Char8 qualified as B8
import Data.Char (digitToInt)
import Text.Parsec
import Text.Parsec.ByteString (Parser)

import Bench.Log

parseLog :: ByteString -> Either String [LogEntry]
parseLog = first show . parse (many entry <* eof) ""

entry :: Parser LogEntry
entry =
  LogEntry
    <$> field
    <* char ' '
    <*> field
    <* char ' '
    <*> field
    <* char ' '
    <*> timestamp
    <* char ' '
    <*> request
    <* char ' '
    <*> decimal
    <* char ' '
    <*> size
    <* char '\n'
  where
    field = B8.pack <$> many1 (noneOf " ")
    request = between (char '"') (char '"') (B8.pack <$> many (noneOf "\""))
    size = Just <$> decimal <|> Nothing <$ char '-'

timestamp :: Parser Timestamp
timestamp =
  between (char '[') (char ']') $
    Timestamp
      <$> decimal
      <* char '/'
      <*> month
      <* char '/'
      <*> decimal
      <* char ':'
      <*> decimal
      <* char ':'
      <*> decimal
      <* char ':'
      <*> decimal
      <* char ' '
      <*> zone
  where
    month = choice (zipWith (\n m -> n <$ try (string m)) [1 ..] months)
    zone = do
      sign <- 1 <$ char '+' <|> (-1) <$ char '-'
      hhmm <- decimal
      pure (sign * (hhmm `div` 100 * 60 + hhmm `rem` 100))

months :: [String]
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

decimal :: Num a => Parser a
decimal =
  foldl' (\n d -> n * 10 + fromIntegral (digitToInt d)) 0 <$> many1 digit
