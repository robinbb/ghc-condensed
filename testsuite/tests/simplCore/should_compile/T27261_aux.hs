{-# LANGUAGE BangPatterns #-}

module T27261_aux (myError) where

import Data.String (String)
import Prelude (undefined)

myError :: [String] -> String -> a
myError !_ _ = undefined
{-# NOINLINE myError #-}
