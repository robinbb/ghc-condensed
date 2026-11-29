{-# OPTIONS_GHC -fno-warn-typed-holes #-}
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! Pattern syntax in expressions

f x = x@x

