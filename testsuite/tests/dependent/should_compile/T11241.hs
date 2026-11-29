{-# LANGUAGE PartialTypeSignatures #-}

module T11241 where

import Data.Function (id)

foo :: forall (a :: _) . a -> a
foo = id
