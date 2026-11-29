{-# OPTIONS_GHC -fno-worker-wrapper #-}

module B where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- data T = T !Int !Bool

{-# NOINLINE g #-}
g :: T -> Int
g (T x _) = x
