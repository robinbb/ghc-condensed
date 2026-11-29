{-# LANGUAGE PatternSynonyms #-}

module T13752a where

import Data.Int (Int)

data T = MkT (forall a. a->a)

pattern P :: (Int -> Int) -> T
pattern P x <- MkT x
