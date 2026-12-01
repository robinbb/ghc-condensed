module DodgyImports where

import Data.Semigroup (ArgMin (..))

-- the import is the test; an unused import is an error
_x :: ArgMin () () -> ()
_x _ = ()
