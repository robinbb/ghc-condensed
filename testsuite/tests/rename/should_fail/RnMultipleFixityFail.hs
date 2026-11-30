module RnMultipleFixityFail where


import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude  -- prelude-imports: no dump; list the names by hand

($$) = ($)

infixr 4 $$
infixl 6 $$
