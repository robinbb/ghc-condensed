module T7167 where

import Data.List hiding (foo)

-- hiding a name the module does not export is an error; the import is the
-- test, and an unused import is an error too
_x = sort []
