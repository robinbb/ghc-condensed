module T9415 where

import Prelude  -- prelude-imports: no dump; list the names by hand

class D a => C a where
  meth :: D a => ()
class C a => D a
