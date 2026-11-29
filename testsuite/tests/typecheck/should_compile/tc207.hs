
-- Tests enhanced polymorphism
{-# OPTIONS_GHC -Wno-x-partial #-}

module ShouldCompile where

import Data.List (null, tail)
import Data.Bool (Bool(True), otherwise)
import Data.Eq (Eq)

foo xs = let
           f :: Eq a => [a] -> [a]
           f [] = []
           f xs | null (g [True]) = []
                | otherwise       = tail (g xs)

           g :: Eq b => [b] -> [b]
           g [] = []
           g xs | null (f "hello") = []
                | otherwise       = tail (f xs)
        in f xs
