{-# LANGUAGE LinearTypes #-}
module LinearGuards where

import Data.Bool (Bool(True))

f :: Bool -> a %1 -> a
f b a | b = a
      | True = a
