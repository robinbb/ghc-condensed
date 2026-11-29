{-# LANGUAGE PartialTypeSignatures #-}
module PartialClassMethodSignature2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class Foo a where
  foo :: (Eq a, _) => a -> a
