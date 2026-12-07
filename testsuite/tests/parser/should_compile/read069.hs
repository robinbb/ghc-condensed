{-# LANGUAGE RelaxedLayout #-}

module ShouldFail where

import Data.Bool (Bool(False))
import Control.Monad (Monad(return))
import Prelude (error)

f x = case x of
         False -> do
    { return x; }
         _ -> error "f: unexpected value"

