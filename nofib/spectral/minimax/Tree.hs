module Tree where

import Data.Eq ((==))
import Prelude (fromInteger)

import Data.List (map)
import Data.Bool (otherwise)
import Data.Ord (Ord((<)))
import Data.Int (Int)
import Text.Show (Show)
import Prelude (Num((-)), error)

data Tree a = Branch a [Tree a] deriving Show{-was:Text-}

repTree :: (a->[a]) -> (a->[a])-> a -> (Tree a)
repTree f g a = Branch a (map (repTree g f) (f a))


mapTree :: (a -> b) -> (Tree a) -> (Tree b)
mapTree f (Branch a l) = Branch (f a) (map (mapTree f) l)

prune :: Int -> (Tree a) -> (Tree a)
prune 0 (Branch a _) = Branch a []
--should be:prune (n+1) (Branch a l) = Branch a (map (prune n) l)
prune n (Branch a l) | n < 0     = error "Tree.prune: < 0"
                     | otherwise = Branch a (map (prune (n-1)) l)

