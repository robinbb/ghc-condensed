
{-# LANGUAGE GADTSyntax #-}

module GadtSyntax001 where

import Data.Char (Char)
import Data.Int (Int)

data Foo a b where
    C1 :: a -> Int -> b -> Foo b a
    C2 :: a -> Char -> Foo a b
    Cs :: Foo a b
