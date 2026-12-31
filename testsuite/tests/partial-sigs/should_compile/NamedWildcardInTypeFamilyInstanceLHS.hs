{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE NamedWildCards #-}
module NamedWildcardInTypeFamilyInstanceLHS where

import Prelude

type family F a where
  F _t = Int
