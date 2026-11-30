{-# LANGUAGE Haskell2010 #-}
{-# OPTIONS_HADDOCK hide #-}

module Ticket61_Hidden where

import GHC.Records (getField)

import Prelude

class C a where
  -- | A comment about f
  f :: a
