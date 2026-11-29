{-# LANGUAGE PartialTypeSignatures, NamedWildCards #-}
module SuperCls where

import Data.Bool (Bool)
import Data.Eq (Eq((==)))
import Data.Ord (Ord)

f :: (Ord a, _) => a -> Bool
-- We'd like to see that the wildcard _ unifies with ()
f x = x == x

