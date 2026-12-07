{-# LANGUAGE GADTs #-}

module T15431 where

import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))

import Data.Coerce
import Prelude (error)

data T t where
  A :: Show (t a) => t a -> T t
  B :: Coercible Int (t a) => t a -> T t

f :: T t -> String
f (A t) = show t
f _ = error "f: unexpected argument"

g :: T t -> Int
g (B t) = coerce t
g _ = error "g: unexpected argument"
