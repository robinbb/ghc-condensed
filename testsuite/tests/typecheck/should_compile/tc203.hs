{-# OPTIONS_GHC -fno-warn-redundant-constraints #-}

-- Check that we can have a forall after a forall

module Foo4 where

import Data.Either (Either)
import Control.Monad (Monad)
import Prelude (undefined)

type AnyE a = forall err. Either err a

foo :: Monad m => AnyE (m t)
foo = undefined
