{-# LANGUAGE DeriveAnyClass #-}
{-# LANGUAGE DeriveGeneric #-}

-- | Log lines of the form @2013-06-29 11:16:23 124.67.34.60 keyboard@, each
-- ending with a line feed.
module Bench.Log
  ( LogEntry (..),
    Timestamp (..),
    IP (..),
    Product (..),
    logDocument,
  )
where

import Control.DeepSeq (NFData)
import Data.ByteString (ByteString)
import Data.ByteString.Char8 qualified as B8
import Data.List (intercalate)
import Data.Word (Word8)
import GHC.Generics (Generic)

-- | A log line.
data LogEntry = LogEntry !Timestamp !IP !Product
  deriving (Eq, Show, Generic, NFData)

-- | Year, month, day, hour, minute, and second.
data Timestamp = Timestamp !Int !Int !Int !Int !Int !Int
  deriving (Eq, Show, Generic, NFData)

-- | An IPv4 address.
data IP = IP !Word8 !Word8 !Word8 !Word8
  deriving (Eq, Show, Generic, NFData)

-- | What was bought.
data Product = Mouse | Keyboard | Monitor | Speakers
  deriving (Eq, Show, Generic, NFData)

-- | A document of 2000 lines.
logDocument :: ByteString
logDocument = B8.pack (concatMap line [0 .. 1999 :: Int])
  where
    line i =
      concat
        [ "2013-06-",
          pad (1 + i `rem` 28),
          " ",
          pad (i `rem` 24),
          ":",
          pad (i `rem` 60),
          ":",
          pad (i * 7 `rem` 60),
          " ",
          intercalate "." [show (i * k `rem` 256) | k <- [1, 3, 7, 11]],
          " ",
          ["mouse", "keyboard", "monitor", "speakers"] !! (i `rem` 4),
          "\n"
        ]
    pad x = if x < 10 then '0' : show x else show x
