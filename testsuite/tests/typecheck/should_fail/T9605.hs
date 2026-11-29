module T9605 where

import Data.Bool (Bool)
import Control.Monad (Monad)
import Prelude (undefined)

f1 :: Monad m => m Bool
f1 = undefined

f2 :: Monad m => m Bool
f2 = f1 undefined
