{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TemplateHaskell #-}
{-# OPTIONS_GHC -Wno-name-shadowing #-}

-- | "Bench.Json" with Flatparse.
module Bench.Json.Flatparse (parseJson) where

import Data.ByteString (ByteString)
import Data.ByteString qualified as B
import Data.Char (chr, digitToInt)
import Data.Scientific (Scientific, scientific)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import FlatParse.Basic hiding (take)
import FlatParse.Basic qualified as F

import Bench.Json (Value (..))

parseJson :: ByteString -> Either String Value
parseJson input =
  case runParser (sc *> value <* eof) input of
    OK v _ -> Right v
    _ -> Left "parse error"

value :: Parser () Value
value =
  $( switch
       [|
         case _ of
           "\"" -> String <$> stringRest
           "{" -> Object <$> (sc *> sepBy member comma <* closeBrace)
           "[" -> Array <$> (sc *> sepBy value comma <* closeBracket)
           "true" -> Bool True <$ sc
           "false" -> Bool False <$ sc
           "null" -> Null <$ sc
           _ -> Number <$> number <* sc
         |]
   )
  where
    member = (,) <$> ($(char '"') *> stringRest) <* $(char ':') <* sc <*> value
    comma = $(char ',') *> sc
    closeBrace = $(char '}') *> sc
    closeBracket = $(char ']') *> sc

-- | The rest of a string after its opening quote, and the white space after
-- it.
stringRest :: Parser () Text
stringRest = T.concat <$> many piece <* $(char '"') <* sc
  where
    piece =
      (T.decodeUtf8 <$> byteStringOf (skipSome plain))
        <|> ($(char '\\') *> escape)
    plain =
      skipFusedSatisfy
        (\c -> c /= '"' && c /= '\\')
        (const True)
        (const True)
        (const True)

escape :: Parser () Text
escape =
  $( switch
       [|
         case _ of
           "\"" -> pure "\""
           "\\" -> pure "\\"
           "/" -> pure "/"
           "b" -> pure "\b"
           "f" -> pure "\f"
           "n" -> pure "\n"
           "r" -> pure "\r"
           "t" -> pure "\t"
           "u" -> codePoint
         |]
   )
  where
    codePoint = do
      digits <- F.take 4
      if B.all isHex digits
        then pure (T.singleton (chr (B.foldl' hex 0 digits)))
        else failed
    isHex d =
      (d >= 48 && d <= 57) || (d >= 65 && d <= 70) || (d >= 97 && d <= 102)
    hex n d = n * 16 + digitToInt (chr (fromIntegral d))

number :: Parser () Scientific
number = do
  negative <- (True <$ $(char '-')) <|> pure False
  whole <- digits
  fraction <- ($(char '.') *> digits) <|> pure B.empty
  e <- (skipSatisfyAscii (\c -> c == 'e' || c == 'E') *> exponent) <|> pure 0
  let coefficient = B.foldl' step (B.foldl' step 0 whole) fraction
      n = scientific coefficient (e - B.length fraction)
  pure (if negative then negate n else n)
  where
    digits = byteStringOf (skipSome (skipSatisfyAscii isDigit))
    step n w = n * 10 + toInteger (w - 48)
    exponent = do
      sign <- (negate <$ $(char '-')) <|> (id <$ $(char '+')) <|> pure id
      sign <$> anyAsciiDecimalInt

sepBy :: Parser () a -> Parser () sep -> Parser () [a]
sepBy p sep = ((:) <$> p <*> many (sep *> p)) <|> pure []

sc :: Parser () ()
sc =
  skipMany
    (skipSatisfyAscii (\c -> c == ' ' || c == '\n' || c == '\r' || c == '\t'))
