{-# LANGUAGE PartialTypeSignatures #-}
module ExtraConstraintsWildcardNotLast where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: (_, Eq a) => a -> a
foo = undefined
