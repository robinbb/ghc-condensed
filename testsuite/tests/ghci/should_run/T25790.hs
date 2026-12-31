module T25790
    ( nest
    , RunS(..)) where

import Prelude

import Control.Monad.Reader

data RunS = RunS { depth :: Int }

nest :: ReaderT RunS IO a -> ReaderT RunS IO a
nest = local (\s -> s { depth = depth s })
