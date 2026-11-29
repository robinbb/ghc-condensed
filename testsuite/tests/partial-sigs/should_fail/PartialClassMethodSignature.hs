{-# LANGUAGE PartialTypeSignatures #-}
module PartialClassMethodSignature where


import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo a where
  foo :: a -> _
