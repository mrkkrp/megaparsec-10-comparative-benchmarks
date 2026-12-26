{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}

-- | JSON values. White space is spaces, tabs, line feeds, and carriage
-- returns; strings are decoded from UTF-8, with @\\u@ escapes taken as code
-- points; numbers are kept exactly as 'Scientific's.
module Bench.Json
  ( Value (..),
    jsonDocument,
  )
where

import Control.DeepSeq (NFData)
import Data.ByteString (ByteString)
import Data.List (intercalate)
import Data.Scientific (Scientific)
import Data.Text (Text)
import Data.Text qualified as T
import Data.Text.Encoding qualified as T
import GHC.Generics (Generic)

-- | A JSON value; the members of an object keep their order.
data Value
  = Object ![(Text, Value)]
  | Array ![Value]
  | String !Text
  | Number !Scientific
  | Bool !Bool
  | Null
  deriving (Eq, Show, Generic, NFData)

-- | An array of 1000 objects.
jsonDocument :: ByteString
jsonDocument =
  T.encodeUtf8 . T.pack $
    "[\n" <> intercalate ",\n" (object <$> [1 .. 1000 :: Int]) <> "\n]\n"
  where
    object i =
      concat
        [ "  {\"id\": ",
          show i,
          ", \"name\": \"café ",
          show i,
          "\", \"price\": ",
          show (fromIntegral i * 1.25 :: Double),
          ", \"delta\": -",
          show (i `rem` 17),
          "e-3, \"tags\": [\"alpha\", \"beta\", \"",
          show (i `rem` 7),
          "\"], \"active\": ",
          if even i then "true" else "false",
          ", \"parent\": null, \"note\": ",
          "\"a \\\"quoted\\\" word, a \\\\ backslash, and \\u00e9\\n\"}"
        ]
