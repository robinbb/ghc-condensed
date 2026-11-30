{-# LANGUAGE UndecidableInstances #-}

{-# OPTIONS_GHC -Wredundant-constraints #-}

module T21765 where

import Prelude (fromInteger)

import Data.Functor (Functor)
import Control.Applicative (Applicative(pure))
import Data.Int (Int)

class Functor f => C f where c :: f Int

instance (Functor f, Applicative f) => C f where c = pure 42
