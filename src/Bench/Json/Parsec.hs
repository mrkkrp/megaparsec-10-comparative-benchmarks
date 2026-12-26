{-# LANGUAGE OverloadedStrings #-}

-- | "Bench.Json" with Parsec.
module Bench.Json.Parsec (parseJson) where

import Data.Bifunctor (first)
import Data.ByteString (ByteString)
import Data.ByteString.Char8 qualified as B8
import Data.Char (chr, digitToInt)
import Data.Scientific (Scientific, scientific)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import Text.Parsec
import Text.Parsec.ByteString (Parser)

import Bench.Json (Value (..))

parseJson :: ByteString -> Either String Value
parseJson = first show . parse (sc *> value <* eof) ""

value :: Parser Value
value = do
  c <- lookAhead anyChar
  case c of
    '"' -> String <$> jstring
    '{' ->
      Object <$> between (symbol '{') (symbol '}') (member `sepBy` symbol ',')
    '[' ->
      Array <$> between (symbol '[') (symbol ']') (value `sepBy` symbol ',')
    't' -> Bool True <$ lexeme (string "true")
    'f' -> Bool False <$ lexeme (string "false")
    'n' -> Null <$ lexeme (string "null")
    _ -> Number <$> lexeme number
  where
    member = (,) <$> jstring <* symbol ':' <*> value

jstring :: Parser Text
jstring = lexeme (char '"' *> (T.concat <$> many piece) <* char '"')
  where
    piece =
      T.decodeUtf8 . B8.pack <$> many1 (noneOf "\"\\") <|> (char '\\' *> escape)

escape :: Parser Text
escape = do
  c <- anyChar
  case c of
    '"' -> pure "\""
    '\\' -> pure "\\"
    '/' -> pure "/"
    'b' -> pure "\b"
    'f' -> pure "\f"
    'n' -> pure "\n"
    'r' -> pure "\r"
    't' -> pure "\t"
    'u' ->
      T.singleton . chr . foldl' (\n d -> n * 16 + digitToInt d) 0
        <$> count 4 hexDigit
    _ -> fail "invalid escape"

number :: Parser Scientific
number = do
  negative <- option False (True <$ char '-')
  whole <- many1 digit
  fraction <- option "" (char '.' *> many1 digit)
  e <- option 0 (oneOf "eE" *> power)
  let coefficient =
        foldl' (\a d -> a * 10 + toInteger (digitToInt d)) 0 (whole ++ fraction)
      n = scientific coefficient (e - length fraction)
  pure (if negative then negate n else n)
  where
    power = do
      sign <- option id (id <$ char '+' <|> negate <$ char '-')
      sign . foldl' (\a d -> a * 10 + digitToInt d) 0 <$> many1 digit

lexeme :: Parser a -> Parser a
lexeme p = p <* sc

symbol :: Char -> Parser ()
symbol c = char c *> sc

sc :: Parser ()
sc = skipMany (satisfy (\c -> c == ' ' || c == '\n' || c == '\r' || c == '\t'))
