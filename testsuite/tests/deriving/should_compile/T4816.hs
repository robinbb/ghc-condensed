{-# LANGUAGE DeriveFunctor #-}

module T4816 where

import Prelude

data Silly a = Silly a

data Baz o = Baz {
     foo :: o,
     bar :: Silly ()
   } deriving (Functor)
