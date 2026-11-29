module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

sig_without_a_defn :: a -> b

f :: a -> b
f = sig_without_a_defn
