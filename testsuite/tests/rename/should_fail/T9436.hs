{-# LANGUAGE RecordWildCards #-}

module T9436 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = T { x :: Int }

f :: T -> Int
f (T' { .. }) = x + 1
