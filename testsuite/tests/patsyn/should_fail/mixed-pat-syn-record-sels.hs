{-# LANGUAGE PatternSynonyms #-}
module Foo where


import Prelude  -- prelude-imports: no dump; list the names by hand

pattern A { a } = Just a
pattern B { b } = Just b

foo :: Maybe a -> Maybe Bool
foo x = x { a = True, b = False }
