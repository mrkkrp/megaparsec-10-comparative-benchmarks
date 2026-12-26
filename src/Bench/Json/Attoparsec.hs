{-# LANGUAGE OverloadedStrings #-}

-- | "Bench.Json" with Attoparsec.
module Bench.Json.Attoparsec (parseJson) where

import Control.Applicative (many, (<|>))
import Data.Attoparsec.ByteString qualified as A
import Data.Attoparsec.ByteString.Char8 qualified as A8
import Data.ByteString (ByteString)
import Data.ByteString qualified as B
import Data.Char (chr, digitToInt)
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import Data.Word (Word8)

import Bench.Json (Value (..))

parseJson :: ByteString -> Either String Value
parseJson = A.parseOnly (sc *> value <* A.endOfInput)

value :: A.Parser Value
value = do
  w <- A.peekWord8'
  case w of
    34 -> String <$> jstring
    123 -> Object <$> brackets 123 125 (member `A.sepBy` symbol 44)
    91 -> Array <$> brackets 91 93 (value `A.sepBy` symbol 44)
    116 -> Bool True <$ lexeme (A.string "true")
    102 -> Bool False <$ lexeme (A.string "false")
    110 -> Null <$ lexeme (A.string "null")
    _ -> Number <$> lexeme number
  where
    member = (,) <$> jstring <* symbol 58 <*> value
    brackets open close p = symbol open *> p <* symbol close

jstring :: A.Parser Text
jstring = lexeme (A.word8 34 *> (T.concat <$> many piece) <* A.word8 34)
  where
    piece = T.decodeUtf8 <$> A.takeWhile1 plain <|> (A.word8 92 *> escape)
    plain w = w /= 34 && w /= 92

escape :: A.Parser Text
escape = do
  w <- A.anyWord8
  case w of
    34 -> pure "\""
    92 -> pure "\\"
    47 -> pure "/"
    98 -> pure "\b"
    102 -> pure "\f"
    110 -> pure "\n"
    114 -> pure "\r"
    116 -> pure "\t"
    117 -> do
      digits <- A.take 4
      if B.all isHex digits
        then pure (T.singleton (chr (B.foldl' hex 0 digits)))
        else fail "invalid \\u escape"
    _ -> fail "invalid escape"
  where
    isHex d =
      (d >= 48 && d <= 57) || (d >= 65 && d <= 70) || (d >= 97 && d <= 102)
    hex n d = n * 16 + digitToInt (chr (fromIntegral d))

number :: A.Parser Scientific
number = do
  negative <- A.option False (True <$ A.word8 45)
  n <- A8.scientific
  pure (if negative then negate n else n)

lexeme :: A.Parser a -> A.Parser a
lexeme p = p <* sc

symbol :: Word8 -> A.Parser ()
symbol w = A.word8 w *> sc

sc :: A.Parser ()
sc = A.skipWhile (\w -> w == 32 || w == 10 || w == 13 || w == 9)
