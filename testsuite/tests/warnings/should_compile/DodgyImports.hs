module DodgyImports where

import Data.Semigroup (ArgMin (..))

-- the import is the test: ArgMin is a type synonym, so ArgMin(..) brings
-- nothing along and is an error; an unused import is an error too
_x :: ArgMin () () -> ()
_x _ = ()
