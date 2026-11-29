{-# LANGUAGE TypeOperators #-}

module B where
import Data.Int (Int)
import Prelude (Double, Float, undefined)
import A

a :: Int :+ Float :+ Double
a = undefined

b :: Int
b = case a of (p,q) -> p

