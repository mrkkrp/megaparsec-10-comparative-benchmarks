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
    <$> timestamp
    <* $(char ' ')
    <*> ip
    <* $(char ' ')
    <*> product'
    <* $(char '\n')

timestamp :: Parser () Timestamp
timestamp =
  Timestamp
    <$> anyAsciiDecimalInt
    <* $(char '-')
    <*> anyAsciiDecimalInt
    <* $(char '-')
    <*> anyAsciiDecimalInt
    <* $(char ' ')
    <*> anyAsciiDecimalInt
    <* $(char ':')
    <*> anyAsciiDecimalInt
    <* $(char ':')
    <*> anyAsciiDecimalInt

ip :: Parser () IP
ip =
  IP
    <$> octet
    <* $(char '.')
    <*> octet
    <* $(char '.')
    <*> octet
    <* $(char '.')
    <*> octet
  where
    octet = fromIntegral <$> anyAsciiDecimalWord

product' :: Parser () Product
product' =
  $( switch
       [|
         case _ of
           "mouse" -> pure Mouse
           "keyboard" -> pure Keyboard
           "monitor" -> pure Monitor
           "speakers" -> pure Speakers
         |]
   )
