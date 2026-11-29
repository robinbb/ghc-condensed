{-# LANGUAGE RecordWildCards #-}
module T8448 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data R = R {r :: Int}
f x = undefined [] {r = x}


