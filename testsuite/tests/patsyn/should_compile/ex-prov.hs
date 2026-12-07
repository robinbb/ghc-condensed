-- Pattern synonyms

{-# LANGUAGE PatternSynonyms, GADTs #-}
module ShouldCompile where

import Data.Bool (Bool, (&&))
import Data.Eq (Eq((==)))
import Prelude (error)

data T a where
        MkT :: (Eq b) => a -> b -> T a

pattern P x y <- MkT x y

f :: T Bool -> Bool
f (P x y) = x && y == y
f _ = error "f: unexpected argument"
