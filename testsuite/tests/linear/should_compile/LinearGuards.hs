{-# LANGUAGE LinearTypes #-}
module LinearGuards where

import Prelude

f :: Bool -> a %1 -> a
f b a | b = a
      | True = a
