{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module T11367 where

import Prelude

pattern A :: Int -> String
pattern A n <- (read -> n) where
        A 0 = "hi"
        A 1 = "bye"
        A _ = error "A: unexpected argument"
