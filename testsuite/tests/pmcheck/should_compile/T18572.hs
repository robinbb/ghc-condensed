{-# OPTIONS_GHC -fforce-recomp #-}

module T18572 where

import Prelude

True = True -- no warning

data SBool (b :: Bool) where
  STrue :: SBool True
  SFalse :: SBool False

STrue = SFalse -- "redundant", not "inaccessible"
