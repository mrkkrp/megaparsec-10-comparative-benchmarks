-- | Comma-separated values: records of fields, each record ending with a
-- line feed or a carriage return and a line feed, and each field either
-- quoted, with doubled quotes standing for one, or a run of bytes other than
-- commas, quotes, and line endings.
module Bench.CSV
  ( Record,
    csvDocuments,
  )
where

import Data.ByteString (ByteString)

-- | A record: its fields, with the quotes of quoted fields removed and
-- doubled quotes undoubled.
type Record = [ByteString]

-- | The documents to parse, by name, as written by @fetch-data.sh@.
csvDocuments :: [(String, FilePath)]
csvDocuments = [("airport codes", "data/airport-codes.csv")]
