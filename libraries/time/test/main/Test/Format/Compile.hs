-- Tests succeed if module compiles
module Test.Format.Compile (

) where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Time

newtype WrappedUTCTime
    = MkWrappedUTCTime UTCTime
    deriving (FormatTime, ParseTime)

newtype Wrapped t
    = MkWrapped t
    deriving (FormatTime, ParseTime)
