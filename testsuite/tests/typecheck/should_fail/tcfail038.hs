-- !!! duplicate class-method declarations

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data NUM = ONE | TWO
instance Eq NUM where
        _ == _ = True
        _ /= _ = False
        _ == _ = False
        _ /= _ = True

