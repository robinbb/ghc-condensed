{-# LANGUAGE PatternSynonyms #-}
module T15517 where

import Prelude

data Nat = Z | S Nat

pattern Zpat = Z

sfrom :: Nat -> () -> Bool
sfrom Zpat  = \_ -> False
sfrom (S Z) = \_ -> False
sfrom _ = error "sfrom: unexpected argument"
