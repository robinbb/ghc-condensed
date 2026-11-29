module T16326_Fail10 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Kind

type Const a b = a

flurmp :: a -> ()
flurmp _ = ()
{-# RULES "flurmp"
    forall (x :: forall a -> a -> a). flurmp x = () #-}
