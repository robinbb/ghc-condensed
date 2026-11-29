{-# LANGUAGE DeriveFunctor #-}
module T8534 where
import Data.Functor (Functor)
data A a = A deriving Functor
