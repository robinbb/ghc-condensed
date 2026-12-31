{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module WildcardInstantiations where


import Prelude

foo :: (Show _a, _) => _a -> _
foo x = show (succ x)

bar :: _ -> _ -> _
bar x y = y x
