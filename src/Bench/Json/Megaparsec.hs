{-# LANGUAGE OverloadedStrings #-}

-- | "Bench.Json" with Megaparsec.
module Bench.Json.Megaparsec (parseJson) where

import Control.Monad (void)
import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.Char (chr, digitToInt)
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import Data.Void (Void)
import Data.Word (Word8)
import Text.Megaparsec
import Text.Megaparsec.Byte
import Text.Megaparsec.Byte.Lexer qualified as L

import Bench.Json (Value (..))

type Parser = Parsec Void ByteString

parseJson :: ByteString -> Either String Value
parseJson = first errorBundlePretty . parse (sc *> value <* eof) ""

value :: Parser Value
value = do
  w <- lookAhead anySingle
  case w of
    34 -> String <$> jstring
    123 ->
      Object <$> between (symbol "{") (symbol "}") (member `sepBy` symbol ",")
    91 -> Array <$> between (symbol "[") (symbol "]") (value `sepBy` symbol ",")
    116 -> Bool True <$ symbol "true"
    102 -> Bool False <$ symbol "false"
    110 -> Null <$ symbol "null"
    _ -> Number <$> lexeme number
  where
    member = (,) <$> jstring <* symbol ":" <*> value

jstring :: Parser Text
jstring = lexeme (char 34 *> (T.concat <$> many piece) <* char 34)
  where
    piece = T.decodeUtf8 <$> takeWhile1P Nothing plain <|> (char 92 *> escape)
    plain w = w /= 34 && w /= 92

escape :: Parser Text
escape = do
  w <- anySingle
  case w of
    34 -> pure "\""
    92 -> pure "\\"
    47 -> pure "/"
    98 -> pure "\b"
    102 -> pure "\f"
    110 -> pure "\n"
    114 -> pure "\r"
    116 -> pure "\t"
    117 -> T.singleton . chr . foldl' (\n d -> n * 16 + d) 0 <$> count 4 hex
    _ -> fail "invalid escape"
  where
    hex = digitToInt . toChar <$> hexDigitChar

number :: Parser Scientific
number = do
  negative <- option False (True <$ char 45)
  n <- L.scientific
  pure (if negative then negate n else n)

lexeme :: Parser a -> Parser a
lexeme = L.lexeme sc

symbol :: ByteString -> Parser ByteString
symbol = L.symbol sc

sc :: Parser ()
sc = void (takeWhileP Nothing (\w -> w == 32 || w == 10 || w == 13 || w == 9))

toChar :: Word8 -> Char
toChar = chr . fromIntegral
