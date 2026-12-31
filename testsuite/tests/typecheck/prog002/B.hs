{-# LANGUAGE TypeOperators #-}

module B where
import Prelude
import A

a :: Int :+ Float :+ Double
a = undefined

b :: Int
b = case a of (p,_) -> p

