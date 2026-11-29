{-# LANGUAGE GADTs, PatternSynonyms #-}

module T10997a where

import Data.Bool (Bool(True))
import Prelude (type (~))

data Exp ty where
  LitB :: Bool -> Exp Bool

pattern Tru :: () => b ~ Bool => Exp b
pattern Tru = LitB True


