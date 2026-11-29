{-# LANGUAGE TemplateHaskell #-}

module T8932 where

import Prelude  -- prelude-imports: no dump; list the names by hand

$([d|
   foo :: a -> a
   foo x = x
  |])

foo :: a
foo = undefined

