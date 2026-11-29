module E where

import Prelude  -- prelude-imports: no dump; list the names by hand

-- Depends on another home unit B
import B
-- Depends on a package
import Control.Applicative

e = b

e' = show B
