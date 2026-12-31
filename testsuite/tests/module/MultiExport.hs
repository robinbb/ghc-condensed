{-# LANGUAGE PatternSynonyms #-}
module Foo ( A(x, x) ) where

import Prelude

data A = A  Int

pattern Pattern{x} = A x
