module SelfDepCls where

import Prelude  -- prelude-imports: no dump; list the names by hand

class C (a :: C)
