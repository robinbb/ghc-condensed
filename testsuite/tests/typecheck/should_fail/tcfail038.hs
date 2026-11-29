-- !!! duplicate class-method declarations

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data NUM = ONE | TWO
instance Eq NUM where
        a == b = True
        a /= b = False
        a == b = False
        a /= b = True

