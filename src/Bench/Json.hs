{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}

-- | JSON values. White space is spaces, tabs, line feeds, and carriage
-- returns; strings are decoded from UTF-8, with @\\u@ escapes taken as code
-- points; numbers are kept exactly as 'Scientific's.
module Bench.Json
  ( Value (..),
    jsonDocuments,
  )
where

import Control.DeepSeq (NFData)
import Data.Scientific (Scientific)
import Data.Text (Text)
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

-- | The documents to parse, by name, as written by @fetch-data.sh@.
jsonDocuments :: [(String, FilePath)]
jsonDocuments =
  [ ("twitter.json", "data/twitter.json"),
    ("canada.json", "data/canada.json"),
    ("citm_catalog.json", "data/citm_catalog.json")
  ]
