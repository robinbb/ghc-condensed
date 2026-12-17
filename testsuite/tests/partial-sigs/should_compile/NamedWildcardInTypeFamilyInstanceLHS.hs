{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE NamedWildCards #-}
module NamedWildcardInTypeFamilyInstanceLHS where

import Data.Int (Int)

type family F a where
  F _t = Int
