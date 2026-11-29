{-# LANGUAGE NamedWildCards #-}
module WildcardInstantiations where


import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: (Show _a, _) => _a -> _
foo x = show (succ x)

bar :: _ -> _ -> _
bar x y = y x
