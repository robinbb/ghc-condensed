{-# LANGUAGE LinearTypes #-}

module TooManyMultiplicities where

import Prelude  -- prelude-imports: no dump; list the names by hand

f :: a %1 %1 -> b
f = undefined
