module PragmaDocs ({-# DEPRECATED "Do not use" #-} contains, x, y) where

import Data.List (elem)
import Data.Bool (Bool)
import Data.Function (flip)
import Data.Foldable (Foldable)
import Data.Eq (Eq)

{-# DEPRECATED contains "Use `elem` instead." #-}
contains :: (Eq a, Foldable f) => f a -> a -> Bool
contains = flip elem

{-# warning x, y "These are useless" #-}
x = ()
y = ()
