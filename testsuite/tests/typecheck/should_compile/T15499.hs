{-# LANGUAGE GADTs #-}
module T15499 (ADT(..), foo)
where

import Prelude (Integer, undefined)

data ADT (p :: Integer) where
  ADT ::
    { a :: a
    , b :: Integer
    } -> ADT p

foo = undefined {b=undefined}
