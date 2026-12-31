module Main where

import Prelude

import ControlMonadClasses (MonadReader)
--import ControlMonadPrimitive ()
import Control.Monad.Trans.State.Lazy (StateT)

main :: (n ~ StateT () IO, MonadReader () n) => IO ()
main = undefined
