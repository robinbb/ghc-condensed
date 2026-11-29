-- | Import a module that imports but doesn't re-export a @default Monoid@

import Data.Monoid (Monoid(mempty))
import System.IO (print)
import UnExportMonoidSum ()

main = print mempty
