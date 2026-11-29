{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE GADTs #-}

module T11811 where

import Data.Bool (Bool)
import Data.Int (Int)
import Prelude (Double)

import Data.Kind

type Test :: forall x. x -> x -> x -> Type
data Test (a :: x) (b :: x) :: x -> Type
  where K :: Test Int Bool Double
