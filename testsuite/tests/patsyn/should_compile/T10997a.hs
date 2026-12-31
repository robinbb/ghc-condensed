{-# LANGUAGE PatternSynonyms #-}

module T10997a where

import Prelude

data Exp ty where
  LitB :: Bool -> Exp Bool

pattern Tru :: () => b ~ Bool => Exp b
pattern Tru = LitB True


