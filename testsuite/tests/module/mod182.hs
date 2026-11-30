{-# LANGUAGE Haskell2010 #-}

-- If 'ImportQualifiedPost' is not enabled 'qualified' can not appear in
-- postpositive position.

import Control.Monad (return)
import Prelude qualified

main = Prelude.undefined
