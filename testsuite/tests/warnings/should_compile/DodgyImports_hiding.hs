module DodgyImports_hiding where

import Data.Semigroup hiding (ArgMin (..))

-- the import is the test: hiding ArgMin(..), a type synonym with nothing
-- to hide along, is an error; an unused import is an error too
_x = Min
