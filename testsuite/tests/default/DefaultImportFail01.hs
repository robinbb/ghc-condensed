-- | Import a module with an unexported @default Monoid@ declaration

import Data.Monoid (Monoid(mempty))
import System.IO (print)
import NonExportMonoidSum ()

main = print mempty
