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
    <$> field
    <* A.word8 32
    <*> field
    <* A.word8 32
    <*> field
    <* A.word8 32
    <*> timestamp
    <* A.word8 32
    <*> request
    <* A.word8 32
    <*> A8.decimal
    <* A.word8 32
    <*> size
    <* A.word8 10
  where
    field = A.takeWhile1 (/= 32)
    request = A.word8 34 *> A.takeWhile (/= 34) <* A.word8 34
    size = Just <$> A8.decimal <|> Nothing <$ A.word8 45

timestamp :: A.Parser Timestamp
timestamp =
  A.word8 91
    *> ( Timestamp
           <$> A8.decimal
           <* A.word8 47
           <*> month
           <* A.word8 47
           <*> A8.decimal
           <* A.word8 58
           <*> A8.decimal
           <* A.word8 58
           <*> A8.decimal
           <* A.word8 58
           <*> A8.decimal
           <* A.word8 32
           <*> zone
       )
    <* A.word8 93
  where
    month = A.choice (zipWith (\n m -> n <$ A.string m) [1 ..] months)
    zone = do
      sign <- 1 <$ A.word8 43 <|> (-1) <$ A.word8 45
      hhmm <- A8.decimal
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
