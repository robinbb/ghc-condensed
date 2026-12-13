module A (f) where

import Data.Maybe (Maybe(Just))

f x = [x]

g x = Just x

-- g stays unexported, which the script relies on; the annotation keeps
-- it alive, since an unused top-level binding is an error here.
{-# ANN g () #-}
