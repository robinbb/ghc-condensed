{-# LANGUAGE PatternSynonyms #-}
module ShouldCompile where

import Data.String (String)
import Text.Show (Show(show))
import Prelude (error)

pattern SinglePair :: (a, a) -> [(a, a)]
pattern SinglePair x = [x]

f :: (Show a) => [(a, a)] -> String
f (SinglePair x) = show x
f _ = error "f: unexpected argument"
