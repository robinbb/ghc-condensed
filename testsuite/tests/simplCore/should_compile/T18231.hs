module T18231 where

import Prelude (fromInteger)

import Data.Function (($))
import Data.Int (Int)
import Prelude (Num((+)))

import Control.Monad (forever)
import Control.Monad.Trans.State.Strict

m :: State Int ()
m = forever $ modify' (+1)
