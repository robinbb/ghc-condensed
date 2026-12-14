{-# OPTIONS_GHC -Wno-typed-holes #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! Pattern syntax in expressions

f x = x@x

