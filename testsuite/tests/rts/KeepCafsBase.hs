
module KeepCafsBase (x) where

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE

x :: Int
x = maybe (error "last: empty list") NE.last (NE.nonEmpty [1..1000])
