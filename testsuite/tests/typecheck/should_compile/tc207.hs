
-- Tests enhanced polymorphism

module ShouldCompile where

import Prelude
import qualified Data.List.NonEmpty as NE

foo xs = let
           f :: Eq a => [a] -> [a]
           f [] = []
           f xs' | null (g [True]) = []
                | otherwise       = maybe (error "tail: empty list") NE.tail (NE.nonEmpty (g xs'))

           g :: Eq b => [b] -> [b]
           g [] = []
           g xs'' | null (f "hello") = []
                | otherwise       = maybe (error "tail: empty list") NE.tail (NE.nonEmpty (f xs''))
        in f xs
