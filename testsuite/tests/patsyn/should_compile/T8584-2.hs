{-# OPTIONS_GHC -Wno-redundant-constraints #-}
{-# LANGUAGE PatternSynonyms #-}

module ShouldCompile where

import Prelude

pattern Single :: Show a => a -> [a]
pattern Single x = [x]

f :: (Show a) => [a] -> a
f (Single x) = x
f _ = error "f: unexpected argument"
