{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module WildcardInstantiations where


import Data.Enum (Enum(succ))
import Text.Show (Show(show))

foo :: (Show _a, _) => _a -> _
foo x = show (succ x)

bar :: _ -> _ -> _
bar x y = y x
