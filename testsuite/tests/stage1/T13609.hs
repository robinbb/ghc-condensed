module M where

import Prelude  -- prelude-imports: no dump; list the names by hand

{-# ANN myId "HLint: ignore" #-}
myId :: a -> a
myId x = x
