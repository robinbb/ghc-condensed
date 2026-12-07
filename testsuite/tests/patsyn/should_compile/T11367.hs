{-# LANGUAGE PatternSynonyms, ViewPatterns #-}
module T11367 where

import Data.Eq ((==))
import Prelude (fromInteger)
import Prelude (error)

import Data.Int (Int)
import Data.String (String)
import Text.Read (read)

pattern A :: Int -> String
pattern A n <- (read -> n) where
        A 0 = "hi"
        A 1 = "bye"
        A _ = error "A: unexpected argument"
