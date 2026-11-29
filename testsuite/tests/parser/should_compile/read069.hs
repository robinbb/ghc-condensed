{-# LANGUAGE RelaxedLayout #-}

module ShouldFail where

import Data.Bool (Bool(False))
import Control.Monad (Monad(return))

f x = case x of
         False -> do
    { return x; }

