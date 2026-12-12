module ShouldFail where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- !!! do must end in an expression
main = do _x <- return ()
