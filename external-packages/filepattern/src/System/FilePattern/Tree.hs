
-- | Build up shared prefix trees
module System.FilePattern.Tree(
    Tree(..), makeTree
    ) where

import Data.List.Extra
import Prelude
import qualified Data.List.NonEmpty as NE


data Tree k v = Tree [v] [(k, Tree k v)]

makeTree :: Ord k => [(v, [k])] -> Tree k v
makeTree = f . sortOn snd
    where
        f xs = Tree (map fst empty) [(fst $ maybe (error "head: empty list") NE.head (NE.nonEmpty gs), f $ map snd gs) | gs <- groups]
            where
                (empty, nonEmpty) = span (null . snd) xs
                groups = groupOn fst [(x, (a,xs')) | (a,x:xs') <- nonEmpty]
