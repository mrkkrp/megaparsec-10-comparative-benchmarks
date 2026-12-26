{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -Wno-name-shadowing #-}

-- | "Bench.Log" with Flatparse.
module Bench.Log.Flatparse (parseLog) where

import Data.ByteString (ByteString)
import FlatParse.Basic

import Bench.Log

parseLog :: ByteString -> Either String [LogEntry]
parseLog input =
  case runParser (many entry <* eof) input of
    OK r _ -> Right r
    _ -> Left "parse error"

entry :: Parser () LogEntry
entry =
  LogEntry
    <$> field
    <* $(char ' ')
    <*> field
    <* $(char ' ')
    <*> field
    <* $(char ' ')
    <*> timestamp
    <* $(char ' ')
    <*> request
    <* $(char ' ')
    <*> anyAsciiDecimalInt
    <* $(char ' ')
    <*> size
    <* $(char '\n')
  where
    field = byteStringOf (skipSome (skipSatisfyAscii (/= ' ')))
    request =
      $(char '"')
        *> byteStringOf (skipMany (skipSatisfyAscii (/= '"')))
        <* $(char '"')
    size = (Just <$> anyAsciiDecimalInt) <|> (Nothing <$ $(char '-'))

timestamp :: Parser () Timestamp
timestamp =
  $(char '[')
    *> ( Timestamp
           <$> anyAsciiDecimalInt
           <* $(char '/')
           <*> month
           <* $(char '/')
           <*> anyAsciiDecimalInt
           <* $(char ':')
           <*> anyAsciiDecimalInt
           <* $(char ':')
           <*> anyAsciiDecimalInt
           <* $(char ':')
           <*> anyAsciiDecimalInt
           <* $(char ' ')
           <*> zone
       )
    <* $(char ']')
  where
    zone = do
      sign <- (1 <$ $(char '+')) <|> ((-1) <$ $(char '-'))
      hhmm <- anyAsciiDecimalInt
      pure (sign * (hhmm `div` 100 * 60 + hhmm `rem` 100))

month :: Parser () Int
month =
  $( switch
       [|
         case _ of
           "Jan" -> pure 1
           "Feb" -> pure 2
           "Mar" -> pure 3
           "Apr" -> pure 4
           "May" -> pure 5
           "Jun" -> pure 6
           "Jul" -> pure 7
           "Aug" -> pure 8
           "Sep" -> pure 9
           "Oct" -> pure 10
           "Nov" -> pure 11
           "Dec" -> pure 12
         |]
   )
