-- | Import a module that imports and re-exports a @default Monoid@

import Data.Monoid (Monoid(mempty))
import System.IO (print)
import ReExportMonoidSum ()

main = print mempty
