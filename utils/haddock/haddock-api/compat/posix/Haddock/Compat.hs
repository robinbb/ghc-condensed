module Haddock.Compat
  ( getProcessID
  , setEncoding
  ) where

import Data.Functor ((<$>))
import Control.Applicative (Applicative(pure))
import Data.Int (Int)
import System.IO (IO)
import Prelude (fromIntegral)

import System.Posix.Types (ProcessID)
import qualified System.Posix.Process as Posix

-- | Windows-only failsafe, not applicable on POSIX plateforms
setEncoding :: IO ()
setEncoding = pure ()

getProcessID :: IO Int
getProcessID = fromIntegral @ProcessID @Int <$> Posix.getProcessID
