-- !!! infix declarations for unknown identifiers aren't allowed

module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

infixl 9 `wibble`
