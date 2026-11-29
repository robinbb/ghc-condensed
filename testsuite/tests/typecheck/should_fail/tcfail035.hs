-- !!! instances with empty where parts: duplicate
--
module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

data NUM = ONE | TWO
instance Num NUM
instance Num NUM
instance Eq NUM
instance Show NUM
