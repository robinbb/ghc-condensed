{-# LANGUAGE PartialTypeSignatures #-}

module T11241 where

import Prelude

foo :: forall (a :: _) . a -> a
foo = id
