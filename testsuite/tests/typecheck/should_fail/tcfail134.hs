-- Class used as a type, recursively

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

class XML a where toXML :: a -> XML