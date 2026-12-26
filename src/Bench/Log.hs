{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}

-- | Lines of a web server's access log in the Common Log Format, such as
-- @199.72.81.55 - - [01/Jul/1995:00:00:01 -0400] "GET / HTTP/1.0" 200 6245@,
-- each ending with a line feed.
module Bench.Log
  ( LogEntry (..),
    Timestamp (..),
    logDocuments,
  )
where

import Control.DeepSeq (NFData)
import Data.ByteString (ByteString)
import GHC.Generics (Generic)

-- | A log line.
data LogEntry = LogEntry
  { -- | Host that made the request
    entryHost :: !ByteString,
    -- | Identity of the user as reported by the client
    entryIdent :: !ByteString,
    -- | Authenticated user
    entryUser :: !ByteString,
    -- | When the request was received
    entryTime :: !Timestamp,
    -- | The request line, without its quotes
    entryRequest :: !ByteString,
    -- | Status code of the response
    entryStatus :: !Int,
    -- | Size of the response in bytes, unless it was not recorded
    entrySize :: !(Maybe Int)
  }
  deriving (Eq, Show, Generic, NFData)

-- | Day, month, year, hour, minute, second, and the offset of the time
-- zone in minutes.
data Timestamp = Timestamp !Int !Int !Int !Int !Int !Int !Int
  deriving (Eq, Show, Generic, NFData)

-- | The documents to parse, by name, as written by @fetch-data.sh@.
logDocuments :: [(String, FilePath)]
logDocuments = [("NASA access log", "data/nasa-access.log")]
