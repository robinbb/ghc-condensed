{-# LANGUAGE NamedWildCards #-}
module NamedWildcardsEnabled where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: _a -> _b
foo x = not x
