{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE PatternSynonyms #-}
module BundledPatterns2 (Vec((:>), Empty), RTree(..)) where

import BundledPatterns

pattern Empty :: Vec 0 a
pattern Empty <- Nil
