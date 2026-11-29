{-# LANGUAGE PartialTypeSignatures #-}
module WildcardInDeriving where

import Prelude  -- prelude-imports: no dump; list the names by hand

data Foo a = Foo a
           deriving (_)
