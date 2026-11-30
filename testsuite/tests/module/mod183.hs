{-# LANGUAGE ImportQualifiedPost #-}

-- 'qualified' can not appear in both pre and postpositive positions.

import Control.Monad (return)
import qualified Prelude qualified

main = Prelude.undefined
