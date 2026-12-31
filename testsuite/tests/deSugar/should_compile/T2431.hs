{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TypeOperators, EmptyCase #-}
module T2431 where

import Prelude

data a :~: b where
  Refl :: a :~: a

absurd :: Int :~: Bool -> a
absurd x = case x of {}
