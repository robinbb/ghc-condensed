module T25790
    ( nest
    , RunS(..)) where

import Data.Int (Int)
import System.IO (IO)

import Control.Monad.Reader

data RunS = RunS { depth :: Int }

nest :: ReaderT RunS IO a -> ReaderT RunS IO a
nest = local (\s -> s { depth = depth s })
