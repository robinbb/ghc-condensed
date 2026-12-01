module DodgyImports_hiding where

import Data.Semigroup hiding (ArgMin (..))

-- the import is the test; an unused import is an error
_x = Min
