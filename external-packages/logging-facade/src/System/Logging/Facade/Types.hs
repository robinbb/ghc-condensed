module System.Logging.Facade.Types where

import Data.Maybe (Maybe)
import Data.Eq (Eq)
import Data.Ord (Ord)
import Data.Bounded (Bounded)
import Data.Enum (Enum)
import Data.Int (Int)
import Data.String (String)
import Text.Read (Read)
import Text.Show (Show)

data LogLevel = TRACE | DEBUG | INFO | WARN | ERROR
  deriving (Eq, Show, Read, Ord, Bounded, Enum)

data Location = Location {
  locationPackage :: String
, locationModule :: String
, locationFile :: String
, locationLine :: Int
, locationColumn :: Int
} deriving (Eq, Show)

data LogRecord = LogRecord {
  logRecordLevel :: LogLevel
, logRecordLocation :: Maybe Location
, logRecordMessage :: String
} deriving (Eq, Show)
