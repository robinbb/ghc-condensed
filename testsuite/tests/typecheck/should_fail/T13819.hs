{-# LANGUAGE DeriveFunctor, TypeApplications #-}

module T13819 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Coerce
import Control.Applicative

newtype A a = A (IO a)
  deriving Functor

instance Applicative A where
  pure = pure @(_ -> WrappedMonad A _) @(_ -> A _) pure
  (<*>) = error "<*>: not implemented"

instance Monad A where
  (>>=) = error ">>=: not implemented"
