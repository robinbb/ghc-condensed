{-# LANGUAGE ExistentialQuantification #-}

-- This test made Hugs fail (Oct 05) because the constraint
-- from the 'toInteger' call escaped from the pattern match

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data T = forall a. C a

test (C x) = toInteger x
