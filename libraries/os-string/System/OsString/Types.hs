module System.OsString.Types
  (
    WindowsString
  , PosixString
  , PlatformString
  , WindowsChar
  , PosixChar
  , PlatformChar
  , OsString
  , OsChar
  )
where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import System.OsString.Internal.Types
