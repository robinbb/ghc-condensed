module T23570 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T23570_aux (T(..))

f :: C a => a -> T a ()
f = meth
