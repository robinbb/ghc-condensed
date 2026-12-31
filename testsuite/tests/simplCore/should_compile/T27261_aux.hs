{-# LANGUAGE BangPatterns #-}

module T27261_aux (myError) where

import Prelude

myError :: [String] -> String -> a
myError !_ _ = undefined
{-# NOINLINE myError #-}
