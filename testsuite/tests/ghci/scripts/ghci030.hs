-- #2082
-- If we :i D or C, we should see parentheses around (Int -> a)


module Foo where

import Prelude

data D = forall a . C (Int -> a) Char

