{-# LANGUAGE TypeFamilies #-}
{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}
module T5821 where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (Num, undefined)

type family T a
type instance T Int = Bool

foo :: Num a => a -> T a
foo = undefined

{-# SPECIALISE foo :: Int -> Bool #-}
{- # SPECIALISE (foo :: Int -> Bool) # -}
{- # SPECIALISE forall x. foo (x::Int) :: Bool # -}
{- # SPECIALISE forall x. (foo :: Int -> Bool) x # -}
