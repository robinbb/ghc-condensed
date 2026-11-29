{-# LANGUAGE Haskell2010 #-}

{-# LANGUAGE GADTSyntax #-}

module GadtSyntaxFail001 where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a b where
    C1 :: a -> Int -> b -> Foo b a
    C2 :: a -> Char -> Foo a Int
    Cs :: Foo a b
