{-# OPTIONS_GHC -fforce-recomp #-}
{-# LANGUAGE GADTs #-}

module T18572 where

import Data.Bool (Bool(False, True))

True = True -- no warning

data SBool (b :: Bool) where
  STrue :: SBool True
  SFalse :: SBool False

STrue = SFalse -- "redundant", not "inaccessible"
