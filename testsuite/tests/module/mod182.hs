{-# LANGUAGE Haskell2010 #-}

-- If 'ImportQualifiedPost' is not enabled 'qualified' can not appear in
-- postpositive position.

import Prelude
import Prelude qualified

main = Prelude.undefined
