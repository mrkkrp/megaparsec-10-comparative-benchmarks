-- | Comma-separated values: records of fields, each record ending with a
-- line feed or a carriage return and a line feed, and each field either
-- quoted, with doubled quotes standing for one, or a run of bytes other than
-- commas, quotes, and line endings.
module Bench.CSV
  ( Record,
    csvDocument,
  )
where

import Data.ByteString (ByteString)
import Data.ByteString.Char8 qualified as B8
import Data.List (intercalate)

-- | A record: its fields, with the quotes of quoted fields removed and
-- doubled quotes undoubled.
type Record = [ByteString]

-- | A document of 2000 records.
csvDocument :: ByteString
csvDocument = B8.pack (concatMap row [1 .. 2000 :: Int])
  where
    row i =
      intercalate
        ","
        [ if i `rem` 5 == 0 then "\"foo\"\" bar\"" else "something",
          show i,
          if even i then "yes" else "",
          "\"here we go\"",
          "\"Meet me in Montauk, at the end.\""
        ]
        <> if i `rem` 3 == 0 then "\r\n" else "\n"
