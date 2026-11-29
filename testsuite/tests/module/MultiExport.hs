{-# LANGUAGE PatternSynonyms #-}
module Foo ( A(x, x) ) where

import Data.Int (Int)

data A = A  Int

pattern Pattern{x} = A x
