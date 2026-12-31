{-# OPTIONS_GHC -Wno-redundant-constraints #-}

-- Check that we can have a forall after a forall

module Foo4 where

import Prelude

type AnyE a = forall err. Either err a

foo :: Monad m => AnyE (m t)
foo = undefined
