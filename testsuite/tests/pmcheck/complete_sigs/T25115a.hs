{-# LANGUAGE PatternSynonyms, ViewPatterns #-}

module T25115a ( data Foo, ABC(..) ) where

import Data.Bool (Bool(True))
import Data.Function (const)

pattern Foo :: a
pattern Foo <- (const True -> True)  -- opaque: a view that can fail
{-# COMPLETE Foo #-}

data ABC = A | B | C
