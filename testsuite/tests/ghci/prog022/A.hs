module A (f) where

import Prelude  -- prelude-imports: no dump; list the names by hand

f x = [x]

g x = Just x

-- g stays unexported, which the script relies on; the annotation keeps
-- it alive, since an unused top-level binding is an error here.
{-# ANN g () #-}
