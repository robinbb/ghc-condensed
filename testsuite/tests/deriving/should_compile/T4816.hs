{-# LANGUAGE DeriveFunctor #-}

module T4816 where

import Data.Functor (Functor)

data Silly a = Silly a

data Baz o = Baz {
     foo :: o,
     bar :: Silly ()
   } deriving (Functor)
