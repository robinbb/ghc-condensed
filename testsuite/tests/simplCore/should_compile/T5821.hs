{-# OPTIONS_GHC -Wno-redundant-constraints #-}
module T5821 where

import Prelude

type family T a
type instance T Int = Bool

foo :: Num a => a -> T a
foo = undefined

{-# SPECIALISE foo :: Int -> Bool #-}
{- # SPECIALISE (foo :: Int -> Bool) # -}
{- # SPECIALISE forall x. foo (x::Int) :: Bool # -}
{- # SPECIALISE forall x. (foo :: Int -> Bool) x # -}
