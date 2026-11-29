{-# LANGUAGE PartialTypeSignatures #-}
module ExtraConstraintsWildcardTwice where

import Prelude  -- prelude-imports: no dump; list the names by hand

foo :: ((_), _) => a -> a
foo = undefined
