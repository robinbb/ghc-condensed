-- | Import a module that re-exports a whole other module that exports a default.
--   The module re-export should *not* re-export the default.

import Prelude
import ReExportShowSumModule

main = print mempty

-- the import is the test, and an unused import is an error
_dummy :: Dummy
_dummy = Dummy
