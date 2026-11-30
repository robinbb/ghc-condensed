{-# LANGUAGE TemplateHaskell #-}
module T24471a where

import Prelude (fromInteger)

import Data.Bool (otherwise)
import Data.Functor (Functor)
import Data.Eq (Eq((==)))
import Prelude (Num((+)))

data List_ a f = Nil_ | Cons_ a f deriving Functor

between alg a b
  | a == b = [|| $$alg Nil_ ||]
  | otherwise = [|| $$alg (Cons_ a $$(between alg (a + 1) b)) ||]
